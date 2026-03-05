// lib/screens/user/invoice_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/models/invoice_model.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/order_item_model.dart'; // ✅ import added
import 'package:restaurant/models/payment_model.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/providers/invoice_provider.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/services/print_service.dart';
import 'package:restaurant/widgets/common/app_button.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({Key? key}) : super(key: key);

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  late int orderId;
  OrderModel? _order;
  PaymentModel? _payment;
  InvoiceModel? _invoice;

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
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );
    final invoiceProvider = Provider.of<InvoiceProvider>(
      context,
      listen: false,
    );
    await orderProvider.loadOrderDetails(orderId);
    await paymentProvider.loadPaymentForOrder(orderId);
    await invoiceProvider.loadInvoiceForOrder(orderId);
    setState(() {
      _order = orderProvider.currentOrder;
      _payment = paymentProvider.currentPayment;
      _invoice = invoiceProvider.currentInvoice;
    });
  }

  Future<void> _printInvoice() async {
    if (_order == null) return;
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final items = orderProvider.currentOrderItems; // get items from provider
    await PrintService.printInvoice(
      _order!,
      items,
    ); // ✅ now passing both parameters
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invoice sent to printer')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice'),
        actions: [
          IconButton(icon: const Icon(Icons.print), onPressed: _printInvoice),
        ],
      ),
      body: _order == null || _payment == null || _invoice == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Text(
                                  'INVOICE',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                              ),
                              const Divider(),
                              const SizedBox(height: 16),
                              Text('Invoice #: ${_invoice!.invoiceNumber}'),
                              Text(
                                'Date: ${Formatters.formatDateTime(DateTime.parse(_order!.orderDate))}',
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Bill To:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text('User ID: ${_order!.userId}'),
                              const SizedBox(height: 16),
                              const Text(
                                'Order Details:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text('Items:'),
                                  Text('(details not shown)'),
                                ],
                              ),
                              const Divider(),
                              _buildRow(
                                'Subtotal:',
                                Formatters.formatCurrency(_order!.totalAmount),
                              ),
                              _buildRow(
                                'Tax:',
                                Formatters.formatCurrency(_order!.taxAmount),
                              ),
                              if (_order!.deliveryCharge != null &&
                                  _order!.deliveryCharge! > 0)
                                _buildRow(
                                  'Delivery:',
                                  Formatters.formatCurrency(
                                    _order!.deliveryCharge!,
                                  ),
                                ),
                              if (_order!.discountAmount > 0)
                                _buildRow(
                                  'Discount:',
                                  Formatters.formatCurrency(
                                    _order!.discountAmount,
                                  ),
                                ),
                              const Divider(),
                              _buildRow(
                                'Total:',
                                Formatters.formatCurrency(_order!.grandTotal),
                                isBold: true,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Payment Method: ${_payment!.paymentMethod}',
                              ),
                              Text(
                                'Transaction ID: ${_payment!.transactionId ?? 'N/A'}',
                              ),
                              Text(
                                'Payment Status: ${_payment!.paymentStatus}',
                              ),
                              const SizedBox(height: 32),
                              const Center(
                                child: Text('Thank you for your order!'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              RouteConstants.userDashboard,
                              (route) => false,
                            );
                          },
                          text: 'Back to Dashboard',
                          type: ButtonType.outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
          Text(
            value,
            style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        ],
      ),
    );
  }
}
