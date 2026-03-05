// lib/screens/admin/delivery_details_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/delivery_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/models/delivery_model.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/enums/delivery_status.dart';
import 'package:restaurant/core/utils/formatters.dart';

class DeliveryDetailsScreen extends StatefulWidget {
  const DeliveryDetailsScreen({Key? key}) : super(key: key);

  @override
  State<DeliveryDetailsScreen> createState() => _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen> {
  late int deliveryId;
  bool _isEditing = false;
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _instructionsController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      deliveryId = args;
      // Load delivery details
      Future.microtask(() {
        // In a real app, you would have a method to get delivery by id.
        // For now, we assume the provider has a method.
        final deliveryProvider = Provider.of<DeliveryProvider>(context, listen: false);
        // If you have a method like loadDeliveryById, call it.
        // We'll just set editing controllers if we have data.
      });
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() {
    // Save changes logic
    _toggleEdit();
  }

  @override
  Widget build(BuildContext context) {
    final deliveryProvider = Provider.of<DeliveryProvider>(context);
    final delivery = deliveryProvider.currentDelivery; // assuming this is set

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Details'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _isEditing ? _saveChanges : _toggleEdit,
          ),
        ],
      ),
      body: delivery == null
          ? const Center(child: Text('No delivery information'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildInfoRow('Order ID', delivery.orderId.toString()),
                            _buildInfoRow('Status', delivery.deliveryStatus),
                            if (delivery.assignedStaffId != null)
                              _buildInfoRow('Assigned Staff', delivery.assignedStaffId.toString()),
                            _buildInfoRow('Created', Formatters.formatDateTime(DateTime.parse(delivery.createdAt))),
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
                            const Text('Delivery Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            _isEditing
                                ? CustomTextField(
                                    controller: _addressController..text = delivery.deliveryAddress,
                                    label: 'Address',
                                  )
                                : Text(delivery.deliveryAddress),
                            const SizedBox(height: 16),
                            const Text('Contact Name', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            _isEditing
                                ? CustomTextField(
                                    controller: _nameController..text = delivery.contactName,
                                    label: 'Name',
                                  )
                                : Text(delivery.contactName),
                            const SizedBox(height: 16),
                            const Text('Contact Phone', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            _isEditing
                                ? CustomTextField(
                                    controller: _phoneController..text = delivery.contactPhone,
                                    label: 'Phone',
                                  )
                                : Text(delivery.contactPhone),
                            if (delivery.deliveryInstructions != null) ...[
                              const SizedBox(height: 16),
                              const Text('Instructions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              _isEditing
                                  ? CustomTextField(
                                      controller: _instructionsController..text = delivery.deliveryInstructions!,
                                      label: 'Instructions',
                                      maxLines: 3,
                                    )
                                  : Text(delivery.deliveryInstructions!),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!_isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              onPressed: () {
                                // Update status
                              },
                              text: 'Mark as Delivered',
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }
}