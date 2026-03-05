// lib/screens/admin/kitchen_display.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/models/order_item_model.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/utils/formatters.dart';

class KitchenDisplay extends StatefulWidget {
  const KitchenDisplay({Key? key}) : super(key: key);

  @override
  State<KitchenDisplay> createState() => _KitchenDisplayState();
}

class _KitchenDisplayState extends State<KitchenDisplay> {
  final Set<int> _expandedOrders = {};

  @override
  void initState() {
    super.initState();
    // Auto-refresh every 30 seconds
    Future.delayed(const Duration(seconds: 30), _refreshOrders);
  }

  void _refreshOrders() {
    if (mounted) {
      Provider.of<OrderProvider>(context, listen: false).loadAllOrders();
    }
  }

  Future<void> _toggleExpand(int orderId) async {
    if (_expandedOrders.contains(orderId)) {
      setState(() {
        _expandedOrders.remove(orderId);
      });
    } else {
      // Load items if not already loaded
      final provider = Provider.of<OrderProvider>(context, listen: false);
      await provider.getOrderItems(orderId); // ensure items are loaded
      setState(() {
        _expandedOrders.add(orderId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    final kitchenOrders = orderProvider.orders
        .where(
          (order) =>
              order.orderStatusEnum == OrderStatus.pending ||
              order.orderStatusEnum == OrderStatus.confirmed ||
              order.orderStatusEnum == OrderStatus.preparing,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Display'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshOrders,
          ),
        ],
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : kitchenOrders.isEmpty
          ? const Center(child: Text('No orders in kitchen'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: kitchenOrders.length,
              itemBuilder: (ctx, index) {
                final order = kitchenOrders[index];
                final isExpanded = _expandedOrders.contains(order.id);
                final items = orderProvider.getCachedOrderItems(order.id!);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          'Order #${order.orderNumber}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Time: ${Formatters.formatTime(DateTime.parse(order.orderDate))}',
                            ),
                            Text('Status: ${order.orderStatus}'),
                            if (items != null) Text('Items: ${items.length}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (order.orderStatusEnum == OrderStatus.pending)
                              ElevatedButton(
                                onPressed: () {
                                  orderProvider.updateOrderStatus(
                                    order.id!,
                                    OrderStatus.confirmed,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Confirm'),
                              ),
                            if (order.orderStatusEnum == OrderStatus.confirmed)
                              ElevatedButton(
                                onPressed: () {
                                  orderProvider.updateOrderStatus(
                                    order.id!,
                                    OrderStatus.preparing,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Start'),
                              ),
                            if (order.orderStatusEnum == OrderStatus.preparing)
                              ElevatedButton(
                                onPressed: () {
                                  orderProvider.updateOrderStatus(
                                    order.id!,
                                    OrderStatus.ready,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Ready'),
                              ),
                            IconButton(
                              icon: Icon(
                                isExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                              ),
                              onPressed: () => _toggleExpand(order.id!),
                            ),
                          ],
                        ),
                      ),
                      if (isExpanded)
                        FutureBuilder<List<OrderItemModel>>(
                          future: orderProvider.getOrderItems(order.id!),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'Error loading items: ${snapshot.error}',
                                ),
                              );
                            }
                            final items = snapshot.data ?? [];
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Order Items:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...items.map((item) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${item.quantity}x ${item.menuItemId}',
                                          ),
                                          Text(
                                            Formatters.formatCurrency(
                                              item.totalPrice,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
