// lib/screens/user/user_dashboard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/cart_provider.dart';
import 'package:restaurant/providers/menu_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/dashboard/stat_card.dart';
import 'package:restaurant/widgets/dashboard/quick_action_card.dart';
import 'package:restaurant/widgets/menu/menu_item_card.dart';
import 'package:restaurant/models/menu_item_model.dart';
import 'package:restaurant/core/utils/formatters.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final menuProvider = Provider.of<MenuProvider>(context, listen: false);
      menuProvider.loadCategories();
      menuProvider.loadMenuItems();
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final userId = Provider.of<AuthProvider>(context, listen: false).currentUser?.id;
      if (userId != null) {
        orderProvider.loadOrdersForUser(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final menuProvider = Provider.of<MenuProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    final recentOrders = orderProvider.orders.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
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
      drawer: const AppDrawer(role: 'user'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${authProvider.currentUser?.name ?? 'User'}!',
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
                  title: 'Total Orders',
                  value: orderProvider.orders.length.toString(),
                  icon: Icons.shopping_bag,
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Pending',
                  value: orderProvider.orders.where((o) => o.orderStatus == 'pending').length.toString(),
                  icon: Icons.pending,
                  color: Colors.orange,
                ),
                StatCard(
                  title: 'Completed',
                  value: orderProvider.orders.where((o) => o.orderStatus == 'completed').length.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                StatCard(
                  title: 'Cart Items',
                  value: Provider.of<CartProvider>(context).itemCount.toString(),
                  icon: Icons.shopping_cart,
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
                  title: 'Browse Menu',
                  icon: Icons.menu_book,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.userMenu);
                  },
                ),
                QuickActionCard(
                  title: 'My Cart',
                  icon: Icons.shopping_cart,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.userCart);
                  },
                ),
                QuickActionCard(
                  title: 'Order History',
                  icon: Icons.history,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.userOrderHistory);
                  },
                ),
                QuickActionCard(
                  title: 'Book Table',
                  icon: Icons.table_restaurant,
                  onTap: () {
                    Navigator.pushNamed(context, RouteConstants.userTableBooking);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Recommended for You',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            menuProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: menuProvider.menuItems.length > 5 ? 5 : menuProvider.menuItems.length,
                      itemBuilder: (ctx, index) {
                        final item = menuProvider.menuItems[index];
                        return Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          child: MenuItemCard(
                            item: item,
                            onTap: () {
                              // Navigate to menu screen with item highlight?
                            },
                          ),
                        );
                      },
                    ),
                  ),
            const SizedBox(height: 24),
            if (recentOrders.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Orders',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...recentOrders.map((order) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(order.orderNumber.substring(0, 1)),
                        ),
                        title: Text('Order #${order.orderNumber}'),
                        subtitle: Text('${Formatters.formatCurrency(order.grandTotal)} • ${order.orderStatus}'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RouteConstants.userOrderDetail,
                            arguments: order.id,
                          );
                        },
                      ),
                    );
                  }).toList(),
                ],
              ),
          ],
        ),
      ),
    );
  }
}