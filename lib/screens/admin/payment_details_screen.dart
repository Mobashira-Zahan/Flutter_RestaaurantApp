// lib/screens/admin/payment_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/core/utils/formatters.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({Key? key}) : super(key: key);

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  late int paymentId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      paymentId = args;
      // Load payment details
      Future.microtask(() {
        final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
        // Assuming you have a method to load payment by id, or you already have it in provider.
        // For now, we'll just use the provider's currentPayment if set.
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final payment = paymentProvider.currentPayment; // assuming this is set

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
      ),
      body: payment == null
          ? const Center(child: Text('No payment information'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow('Order ID', payment.orderId.toString()),
                      const Divider(),
                      _buildRow('Amount', Formatters.formatCurrency(payment.amount)),
                      _buildRow('Method', payment.paymentMethod),
                      _buildRow('Status', payment.paymentStatus),
                      if (payment.transactionId != null)
                        _buildRow('Transaction ID', payment.transactionId!),
                      _buildRow('Payment Date', Formatters.formatDateTime(DateTime.parse(payment.paymentDate))),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}