// lib/screens/user/table_booking.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/booking_provider.dart';
import 'package:restaurant/providers/table_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/models/booking_model.dart';
import 'package:restaurant/core/utils/validators.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:intl/intl.dart';

class TableBookingScreen extends StatefulWidget {
  const TableBookingScreen({Key? key}) : super(key: key);

  @override
  State<TableBookingScreen> createState() => _TableBookingScreenState();
}

class _TableBookingScreenState extends State<TableBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int? _selectedTableId;
  final _guestController = TextEditingController();
  final _requestsController = TextEditingController();

  List<Map<String, dynamic>> _availableTables = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<TableProvider>(context, listen: false).loadTables();
    });
  }

  @override
  void dispose() {
    _guestController.dispose();
    _requestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _updateAvailableTables() {
    final tableProvider = Provider.of<TableProvider>(context, listen: false);
    final allTables = tableProvider.tables;
    // In a real app, you would check bookings for the selected date/time
    // For simplicity, we just show all available tables
    _availableTables = allTables
        .where((t) => t.status == 'available')
        .map((t) => {'id': t.id, 'number': t.tableNumber, 'capacity': t.capacity})
        .toList();
  }

  Future<void> _bookTable() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTableId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a table')),
      );
      return;
    }
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser!.id!;
    final booking = BookingModel(
      userId: userId,
      tableId: _selectedTableId!,
      bookingDate: DateFormat('yyyy-MM-dd').format(_selectedDate),
      bookingTime: _selectedTime.format(context),
      guestCount: int.parse(_guestController.text.trim()),
      specialRequests: _requestsController.text.trim().isEmpty ? null : _requestsController.text.trim(),
      status: 'confirmed',
      createdAt: DateTime.now().toIso8601String(),
    );
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final id = await bookingProvider.createBooking(booking);
    if (id > 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Table booked successfully')),
        );
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking failed'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);
    _updateAvailableTables();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Table'),
      ),
      body: tableProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Booking Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Date'),
                      subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectDate,
                    ),
                    ListTile(
                      title: const Text('Time'),
                      subtitle: Text(_selectedTime.format(context)),
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectTime,
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _guestController,
                      label: 'Number of Guests',
                      keyboardType: TextInputType.number,
                      validator: (val) => Validators.validatePositiveNumber(val, fieldName: 'Guests'),
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _requestsController,
                      label: 'Special Requests (optional)',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Available Tables',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _availableTables.isEmpty
                        ? const Text('No tables available for this date/time')
                        : Column(
                            children: _availableTables.map((table) {
                              return RadioListTile<int>(
                                title: Text('Table ${table['number']} (Capacity: ${table['capacity']})'),
                                value: table['id'],
                                groupValue: _selectedTableId,
                                onChanged: (val) {
                                  setState(() {
                                    _selectedTableId = val;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                    const SizedBox(height: 24),
                    AppButton(
                      onPressed: _bookTable,
                      text: 'Confirm Booking',
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}