// lib/screens/user/order_detail.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/providers/delivery_provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/delivery/delivery_timeline.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({Key? key}) : super(key: key);

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late int orderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      orderId = args;
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    await orderProvider.loadOrderDetails(orderId);
    await paymentProvider.loadPaymentForOrder(orderId);
    await deliveryProvider.loadDeliveryForOrder(orderId);
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final deliveryProvider = Provider.of<DeliveryProvider>(context);
    final order = orderProvider.currentOrder;
    final items = orderProvider.currentOrderItems;
    final payment = paymentProvider.currentPayment;
    final delivery = deliveryProvider.currentDelivery;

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
                              Text('Status: ${order.orderStatus}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('Order Date: ${Formatters.formatDateTime(DateTime.parse(order.orderDate))}'),
                              if (order.deliveryDate != null)
                                Text('Delivery Date: ${Formatters.formatDateTime(DateTime.parse(order.deliveryDate!))}'),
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
                              const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...items.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${item.quantity}x ${item.menuItemId}'), // ideally fetch name
                                      Text(Formatters.formatCurrency(item.totalPrice)),
                                    ],
                                  ),
                                );
                              }).toList(),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Subtotal:'),
                                  Text(Formatters.formatCurrency(order.totalAmount)),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Tax:'),
                                  Text(Formatters.formatCurrency(order.taxAmount)),
                                ],
                              ),
                              if (order.deliveryCharge != null && order.deliveryCharge! > 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Delivery:'),
                                    Text(Formatters.formatCurrency(order.deliveryCharge!)),
                                  ],
                                ),
                              if (order.discountAmount > 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Discount:'),
                                    Text(Formatters.formatCurrency(order.discountAmount)),
                                  ],
                                ),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    Formatters.formatCurrency(order.grandTotal),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (payment != null)
                        Card(
                          child: ListTile(
                            title: const Text('Payment'),
                            subtitle: Text('${payment.paymentMethod} - ${payment.paymentStatus}'),
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (delivery != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Delivery', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('Status: ${delivery.deliveryStatus}'),
                                Text('Address: ${delivery.deliveryAddress}'),
                                Text('Contact: ${delivery.contactName} (${delivery.contactPhone})'),
                                const SizedBox(height: 8),
                                DeliveryTimeline(status: delivery.deliveryStatusEnum),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}