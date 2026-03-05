// lib/screens/staff/staff_dashboard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/notification_provider.dart';
import 'package:restaurant/providers/attendance_provider.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/dashboard/stat_card.dart';
import 'package:restaurant/widgets/dashboard/quick_action_card.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/utils/formatters.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({Key? key}) : super(key: key);

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;
      if (userId != null) {
        // Load staff-specific data
        Provider.of<OrderProvider>(context, listen: false).loadAllOrders(); // staff sees all orders? or filtered? For simplicity, load all.
        Provider.of<NotificationProvider>(context, listen: false).loadNotifications(userId);
        // For attendance, need staffId. We'll need to get staffId from staffProvider.
        // We'll assume we have a method to get staffId from userId.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    // Count pending orders for kitchen/delivery staff
    final pendingOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.pending)
        .length;
    final preparingOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.preparing)
        .length;
    final readyOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.ready)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                if (notificationProvider.unreadCount > 0)
                  Positioned(
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${notificationProvider.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              Navigator.pushNamed(context, RouteConstants.staffNotifications);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, RouteConstants.auth);
              }
            },
          ),
        ],
      ),
      drawer: const AppDrawer(role: 'staff'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${authProvider.currentUser?.name ?? 'Staff'}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  title: 'Pending Orders',
                  value: pendingOrders.toString(),
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                ),
                StatCard(
                  title: 'Preparing',
                  value: preparingOrders.toString(),
                  icon: Icons.restaurant,
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Ready',
                  value: readyOrders.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                StatCard(
                  title: 'Notifications',
                  value: notificationProvider.unreadCount.toString(),
                  icon: Icons.notifications,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2,
              children: [
                QuickActionCard(
                  title: 'My Attendance',
                  icon: Icons.event_note,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.staffAttendance);
                  },
                ),
                QuickActionCard(
                  title: 'Shift Calendar',
                  icon: Icons.calendar_today,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.staffShiftCalendar);
                  },
                ),
                QuickActionCard(
                  title: 'Notifications',
                  icon: Icons.notifications,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.staffNotifications);
                  },
                ),
                QuickActionCard(
                  title: 'Profile',
                  icon: Icons.person,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.staffProfile);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Recent Notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            notificationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : notificationProvider.notifications.isEmpty
                    ? const Text('No notifications')
                    : Column(
                        children: notificationProvider.notifications.take(3).map((notification) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: notification.isRead == 0 ? Colors.blue : Colors.grey,
                                child: Icon(
                                  notification.type == 'order' ? Icons.shopping_bag : Icons.info,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(notification.title),
                              subtitle: Text(notification.body),
                              trailing: Text(
                                Formatters.timeAgo(DateTime.parse(notification.createdAt)),
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () {
                                // Mark as read and navigate
                                if (notification.isRead == 0) {
                                  Provider.of<NotificationProvider>(context, listen: false)
                                      .markAsRead(notification.id!);
                                }
                                // Optionally navigate to related screen
                              },
                            ),
                          );
                        }).toList(),
                      ),
          ],
        ),
      ),
    );
  }
}