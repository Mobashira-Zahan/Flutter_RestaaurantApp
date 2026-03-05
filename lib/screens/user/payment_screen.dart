// lib/screens/user/payment_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/providers/invoice_provider.dart'; // ✅ নতুন import
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/payment_model.dart';
import 'package:restaurant/models/invoice_model.dart'; // ✅ নতুন import
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/enums/payment_status.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/common/app_button.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({Key? key}) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late int orderId;
  OrderModel? _order;
  String _selectedMethod = 'Cash';
  final List<String> _paymentMethods = ['Cash', 'Card', 'Mobile Banking'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      orderId = args;
      _loadOrder();
    }
  }

  Future<void> _loadOrder() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.loadOrderDetails(orderId);
    setState(() {
      _order = orderProvider.currentOrder;
    });
  }

  Future<void> _processPayment() async {
    if (_order == null) return;
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );
    final payment = PaymentModel(
      orderId: _order!.id!,
      amount: _order!.grandTotal,
      paymentMethod: _selectedMethod,
      paymentStatus: PaymentStatus.paid.name, // assume success
      transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      paymentDate: DateTime.now().toIso8601String(),
      createdAt: DateTime.now().toIso8601String(),
    );
    final paymentId = await paymentProvider.createPayment(payment);
    if (paymentId > 0) {
      // Update order payment status
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      await orderProvider.updatePaymentStatus(_order!.id!, PaymentStatus.paid);

      // **ইনভয়েস জেনারেট করুন**
      final invoiceProvider = Provider.of<InvoiceProvider>(
        context,
        listen: false,
      );
      final invoice = InvoiceModel(
        orderId: _order!.id!,
        invoiceNumber: 'INV-${_order!.orderNumber}',
        invoiceDate: DateTime.now().toIso8601String(),
        pdfPath: null, // পরে PDF জেনারেট করে পাথ আপডেট করা যাবে
        createdAt: DateTime.now().toIso8601String(),
      );
      await invoiceProvider.createInvoice(invoice);

      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          RouteConstants.userInvoice,
          arguments: _order!.id,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: _order == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Order #: ${_order!.orderNumber}'),
                          Text(
                            'Total Amount: ${Formatters.formatCurrency(_order!.grandTotal)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Payment Method',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._paymentMethods.map((method) {
                    return RadioListTile<String>(
                      title: Text(method),
                      value: method,
                      groupValue: _selectedMethod,
                      onChanged: (val) {
                        setState(() {
                          _selectedMethod = val!;
                        });
                      },
                    );
                  }).toList(),
                  const Spacer(),
                  AppButton(
                    onPressed: _processPayment,
                    text:
                        'Pay ${Formatters.formatCurrency(_order!.grandTotal)}',
                  ),
                ],
              ),
            ),
    );
  }
}
