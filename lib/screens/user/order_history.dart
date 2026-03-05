// lib/screens/user/order_history.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/order/order_card.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({Key? key}) : super(key: key);

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final userId = Provider.of<AuthProvider>(context, listen: false).currentUser?.id;
      if (userId != null) {
        Provider.of<OrderProvider>(context, listen: false).loadOrdersForUser(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : orderProvider.orders.isEmpty
              ? const Center(child: Text('No orders yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orderProvider.orders.length,
                  itemBuilder: (ctx, index) {
                    final order = orderProvider.orders[index];
                    return OrderCard(
                      order: order,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RouteConstants.userOrderDetail,
                          arguments: order.id,
                        );
                      },
                    );
                  },
                ),
    );
  }
}