// lib/screens/user/delivery_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/delivery_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/models/delivery_model.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/core/enums/delivery_status.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/core/utils/validators.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/widgets/delivery/delivery_timeline.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({Key? key}) : super(key: key);

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  late int orderId;
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _instructionsController = TextEditingController();
  bool _isExisting = false;
  DeliveryModel? _delivery;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      orderId = args;
      _loadDelivery();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadDelivery() async {
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    await deliveryProvider.loadDeliveryForOrder(orderId);
    final delivery = deliveryProvider.currentDelivery;
    if (delivery != null) {
      setState(() {
        _isExisting = true;
        _delivery = delivery;
      });
    }
  }

  Future<void> _createDelivery() async {
    if (!_formKey.currentState!.validate()) return;
    final delivery = DeliveryModel(
      orderId: orderId,
      deliveryAddress: _addressController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      contactName: _nameController.text.trim(),
      deliveryInstructions: _instructionsController.text.trim().isEmpty ? null : _instructionsController.text.trim(),
      deliveryStatus: DeliveryStatus.pending.name,
      createdAt: DateTime.now().toIso8601String(),
    );
    final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
    final id = await deliveryProvider.createDelivery(delivery);
    if (id > 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delivery details saved')),
        );
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save delivery'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deliveryProvider = Provider.of<DeliveryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Information'),
      ),
      body: deliveryProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isExisting
              ? _buildExistingDelivery()
              : _buildDeliveryForm(),
    );
  }

  Widget _buildDeliveryForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please provide delivery details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _nameController,
              label: 'Recipient Name',
              validator: Validators.validateRequired,
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _phoneController,
              label: 'Contact Phone',
              keyboardType: TextInputType.phone,
              validator: Validators.validatePhone,
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _addressController,
              label: 'Delivery Address',
              maxLines: 3,
              validator: Validators.validateRequired,
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _instructionsController,
              label: 'Additional Instructions (optional)',
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            AppButton(
              onPressed: _createDelivery,
              text: 'Save Delivery Info',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingDelivery() {
    return Padding(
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
                  const Text('Delivery Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Name: ${_delivery!.contactName}'),
                  Text('Phone: ${_delivery!.contactPhone}'),
                  Text('Address: ${_delivery!.deliveryAddress}'),
                  if (_delivery!.deliveryInstructions != null)
                    Text('Instructions: ${_delivery!.deliveryInstructions}'),
                  const Divider(),
                  Text('Status: ${_delivery!.deliveryStatus}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Delivery Timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DeliveryTimeline(status: _delivery!.deliveryStatusEnum),
        ],
      ),
    );
  }
}