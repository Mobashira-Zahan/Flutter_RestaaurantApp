// lib/screens/admin/admin_dashboard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/report_provider.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/dashboard/stat_card.dart';
import 'package:restaurant/widgets/dashboard/quick_action_card.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/utils/formatters.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      orderProvider.loadAllOrders();
      final reportProvider = Provider.of<ReportProvider>(context, listen: false);
      final now = DateTime.now();
      reportProvider.loadSalesSummary(now.subtract(const Duration(days: 30)), now);
      reportProvider.loadPopularItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final reportProvider = Provider.of<ReportProvider>(context);

    final pendingOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.pending)
        .length;

    final preparingOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.preparing)
        .length;

    final completedOrders = orderProvider.orders
        .where((o) => o.orderStatusEnum == OrderStatus.completed)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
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
      drawer: const AppDrawer(role: 'admin'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${authProvider.currentUser?.name}',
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
                  title: 'Completed',
                  value: completedOrders.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                StatCard(
                  title: 'Total Orders',
                  value: orderProvider.orders.length.toString(),
                  icon: Icons.shopping_bag,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (reportProvider.salesSummary != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sales Summary (Last 30 days)',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Revenue:'),
                          Text(
                            Formatters.formatCurrency(
                                reportProvider.salesSummary!['total_revenue'] ?? 0),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Orders:'),
                          Text(
                            '${reportProvider.salesSummary!['total_orders'] ?? 0}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                  title: 'Manage Menu',
                  icon: Icons.menu_book,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.adminManageMenu);
                  },
                ),
                QuickActionCard(
                  title: 'Orders',
                  icon: Icons.list_alt,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.adminOrders);
                  },
                ),
                QuickActionCard(
                  title: 'Staff',
                  icon: Icons.people,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.adminStaffManagement);
                  },
                ),
                QuickActionCard(
                  title: 'Tables',
                  icon: Icons.table_restaurant,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.adminTableManagement);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}