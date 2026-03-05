// lib/screens/admin/order_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/providers/delivery_provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/enums/payment_status.dart';
import 'package:restaurant/core/utils/formatters.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late int orderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      orderId = args;
      Future.microtask(() {
        final orderProvider = Provider.of<OrderProvider>(
          context,
          listen: false,
        );
        orderProvider.loadOrderDetails(orderId);
        final paymentProvider = Provider.of<PaymentProvider>(
          context,
          listen: false,
        );
        paymentProvider.loadPaymentForOrder(orderId);
        final deliveryProvider = Provider.of<DeliveryProvider>(
          context,
          listen: false,
        );
        deliveryProvider.loadDeliveryForOrder(orderId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final deliveryProvider = Provider.of<DeliveryProvider>(context);
    final order = orderProvider.currentOrder;
    final items = orderProvider.currentOrderItems;

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order?.orderNumber ?? ''}'),
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : order == null
              ? const Center(child: Text('Order not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order Status: ${order.orderStatus}',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              DropdownButton<OrderStatus>(
                                value: order.orderStatusEnum,
                                items: OrderStatus.values.map((status) {
                                  return DropdownMenuItem(
                                    value: status,
                                    child: Text(status.displayName),
                                  );
                                }).toList(),
                                onChanged: (newStatus) {
                                  if (newStatus != null) {
                                    orderProvider.updateOrderStatus(order.id!, newStatus);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Order Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...items.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${item.quantity}x ${item.menuItemId}'),
                                      Text(Formatters.formatCurrency(item.totalPrice)),
                                    ],
                                  ),
                                );
                              }).toList(),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(Formatters.formatCurrency(order.grandTotal),
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: ListTile(
                          title: const Text('Payment'),
                          subtitle: paymentProvider.currentPayment != null
                              ? Text('${paymentProvider.currentPayment!.paymentMethod} - ${paymentProvider.currentPayment!.paymentStatus}')
                              : const Text('Not available'),
                          trailing: IconButton(
                            icon: const Icon(Icons.visibility),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                RouteConstants.adminPaymentDetails,
                                arguments: paymentProvider.currentPayment?.id,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: ListTile(
                          title: const Text('Delivery'),
                          subtitle: deliveryProvider.currentDelivery != null
                              ? Text('Status: ${deliveryProvider.currentDelivery!.deliveryStatus}')
                              : const Text('Not available'),
                          trailing: IconButton(
                            icon: const Icon(Icons.visibility),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                RouteConstants.adminDeliveryDetails,
                                arguments: deliveryProvider.currentDelivery?.id,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}