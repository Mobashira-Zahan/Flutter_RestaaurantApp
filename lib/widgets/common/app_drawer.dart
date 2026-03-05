// lib/widgets/common/app_drawer.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/core/enums/user_role.dart';

class AppDrawer extends StatelessWidget {
  final String role; // 'admin', 'user', 'staff'
  const AppDrawer({Key? key, required this.role}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header with user info
            UserAccountsDrawerHeader(
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  user?.name?[0].toUpperCase() ?? 'U',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              accountName: Text(user?.name ?? 'User'),
              accountEmail: Text(user?.email ?? ''),
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            ),

            // Dashboard (Home)
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                if (role == 'admin') {
                  Navigator.pushReplacementNamed(
                    context,
                    RouteConstants.adminDashboard,
                  );
                } else if (role == 'staff') {
                  Navigator.pushReplacementNamed(
                    context,
                    RouteConstants.staffDashboard,
                  );
                } else {
                  Navigator.pushReplacementNamed(
                    context,
                    RouteConstants.userDashboard,
                  );
                }
              },
            ),

            if (role == 'admin') _buildAdminMenu(context),
            if (role == 'user') _buildUserMenu(context),
            if (role == 'staff') _buildStaffMenu(context),

            const Divider(),

            // Profile
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                if (role == 'admin') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Admin profile coming soon')),
                  );
                } else if (role == 'staff') {
                  Navigator.pushNamed(context, RouteConstants.staffProfile);
                } else {
                  Navigator.pushNamed(context, RouteConstants.userProfile);
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
                if (role == 'staff') {
                  Navigator.pushNamed(
                    context,
                    RouteConstants.staffNotifications,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifications coming soon')),
                  );
                }
              },
            ),

            const Divider(),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                await authProvider.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, RouteConstants.auth);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Admin menu
  Widget _buildAdminMenu(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.menu_book),
          title: const Text('Manage Menu'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminManageMenu);
          },
        ),
        ListTile(
          leading: const Icon(Icons.list_alt),
          title: const Text('All Orders'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminOrders);
          },
        ),
        ListTile(
          leading: const Icon(Icons.people),
          title: const Text('Staff Management'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminStaffManagement);
          },
        ),
        ListTile(
          leading: const Icon(Icons.table_restaurant),
          title: const Text('Table Management'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminTableManagement);
          },
        ),
        ListTile(
          leading: const Icon(Icons.inventory),
          title: const Text('Inventory'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminInventory);
          },
        ),
        ListTile(
          leading: const Icon(Icons.kitchen),
          title: const Text('Kitchen Display'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminKitchenDisplay);
          },
        ),
        ListTile(
          leading: const Icon(Icons.bar_chart),
          title: const Text('Reports'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminReports);
          },
        ),
        ListTile(
          leading: const Icon(Icons.analytics),
          title: const Text('Analytics'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminAnalytics);
          },
        ),
        ListTile(
          leading: const Icon(Icons.event),
          title: const Text('Attendance'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminAttendance);
          },
        ),
        ListTile(
          leading: const Icon(Icons.event_note),
          title: const Text('Leave Requests'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminLeaveRequests);
          },
        ),
        ListTile(
          leading: const Icon(Icons.attach_money),
          title: const Text('Salary Generation'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.adminSalaryGeneration);
          },
        ),
        
        
      ],
    );
  }

  Widget _buildUserMenu(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.restaurant_menu),
          title: const Text('Browse Menu'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.userMenu);
          },
        ),
        ListTile(
          leading: const Icon(Icons.shopping_cart),
          title: const Text('My Cart'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.userCart);
          },
        ),
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Order History'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.userOrderHistory);
          },
        ),
        ListTile(
          leading: const Icon(Icons.table_restaurant),
          title: const Text('Book Table'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.userTableBooking);
          },
        ),
      ],
    );
  }

  Widget _buildStaffMenu(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.dashboard),
          title: const Text('Dashboard'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushReplacementNamed(
              context,
              RouteConstants.staffDashboard,
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.event_note),
          title: const Text('My Attendance'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.staffAttendance);
          },
        ),
        ListTile(
          leading: const Icon(Icons.calendar_today),
          title: const Text('Shift Calendar'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.staffShiftCalendar);
          },
        ),
        ListTile(
          leading: const Icon(Icons.notifications),
          title: const Text('Notifications'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.staffNotifications);
          },
        ),
        ListTile(
          leading: const Icon(Icons.event),
          title: const Text('Leave Request'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.staffLeaveRequest);
          },
        ),
        ListTile(
          leading: const Icon(Icons.attach_money),
          title: const Text('Salary History'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, RouteConstants.staffSalaryHistory);
          },
        ),
      ],
    );
  }
}
