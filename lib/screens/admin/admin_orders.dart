// lib/screens/admin/admin_orders.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/widgets/order/order_card.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/enums/order_status.dart';

class AdminOrders extends StatefulWidget {
  const AdminOrders({Key? key}) : super(key: key);

  @override
  State<AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<AdminOrders> {
  OrderStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).loadAllOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    var orders = orderProvider.orders;
    if (_selectedFilter != null) {
      orders = orders.where((o) => o.orderStatusEnum == _selectedFilter).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Orders'),
        actions: [
          PopupMenuButton<OrderStatus?>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('All')),
              ...OrderStatus.values.map((status) => PopupMenuItem(
                    value: status,
                    child: Text(status.displayName),
                  )),
            ],
          ),
        ],
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text('No orders'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (ctx, index) {
                    final order = orders[index];
                    return OrderCard(
                      order: order,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RouteConstants.adminOrderDetails,
                          arguments: order.id,
                        );
                      },
                    );
                  },
                ),
    );
  }
}