// lib/screens/admin/salary_generation_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/salary_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/models/salary_payment_model.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/services/notification_service.dart';
import 'package:intl/intl.dart';

class SalaryGenerationScreen extends StatefulWidget {
  const SalaryGenerationScreen({Key? key}) : super(key: key);

  @override
  State<SalaryGenerationScreen> createState() => _SalaryGenerationScreenState();
}

class _SalaryGenerationScreenState extends State<SalaryGenerationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  int? _selectedStaffId;
  DateTime _selectedMonth = DateTime.now();
  SalaryPaymentModel? _editingPayment;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<StaffProvider>(context, listen: false).loadStaff();
      Provider.of<SalaryProvider>(context, listen: false).loadAllPayments();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = picked;
      });
    }
  }

  Future<void> _generateSalary() async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedStaffId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a staff member')),
      );
      return;
    }

    final salaryProvider = Provider.of<SalaryProvider>(context, listen: false);
    final monthStr = DateFormat('yyyy-MM').format(_selectedMonth);

    if (_editingPayment == null) {
      final payment = SalaryPaymentModel(
        staffId: _selectedStaffId!,
        amount: double.parse(_amountController.text.trim()),
        month: monthStr,
        paymentDate: DateTime.now().toIso8601String(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now().toIso8601String(),
      );

      final id = await salaryProvider.generatePayment(payment);

      if (id > 0) {
        NotificationService().notifySalaryGenerated(
          _selectedStaffId!,
          payment.amount,
          monthStr,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Salary generated successfully')),
          );
        }
      }
    } else {
      final updated = SalaryPaymentModel(
        id: _editingPayment!.id,
        staffId: _selectedStaffId!,
        amount: double.parse(_amountController.text.trim()),
        month: monthStr,
        paymentDate: DateTime.now().toIso8601String(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: _editingPayment!.createdAt,
      );

      await salaryProvider.updateSalary(updated);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Salary updated successfully')),
        );
      }
    }

    _clearForm();
    salaryProvider.loadAllPayments();
  }

  void _clearForm() {
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _selectedStaffId = null;
      _editingPayment = null;
    });
  }

  void _editPayment(SalaryPaymentModel payment) {
    setState(() {
      _editingPayment = payment;
      _selectedStaffId = payment.staffId;
      _selectedMonth = DateTime.parse('${payment.month}-01');
      _amountController.text = payment.amount.toString();
      _notesController.text = payment.notes ?? '';
    });
  }

  Future<void> _deletePayment(int paymentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Salary'),
        content: const Text(
          'Are you sure you want to delete this salary record?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final salaryProvider = Provider.of<SalaryProvider>(
        context,
        listen: false,
      );

      await salaryProvider.deleteSalary(paymentId);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Salary deleted')));
      }

      salaryProvider.loadAllPayments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffProvider = Provider.of<StaffProvider>(context);
    final salaryProvider = Provider.of<SalaryProvider>(context);
    final staffList = staffProvider.staffList;
    final payments = salaryProvider.payments;

    return Scaffold(
      appBar: AppBar(title: const Text('Salary Management')),
      drawer: const AppDrawer(role: 'admin'),
      body: staffProvider.isLoading || salaryProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        // ✅ FIX ADDED HERE
                        key: _formKey,
                        child: Column(
                          children: [
                            Text(
                              _editingPayment == null
                                  ? 'Generate Salary'
                                  : 'Edit Salary',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<int>(
                              value: _selectedStaffId,
                              items: staffList.map<DropdownMenuItem<int>>((
                                staff,
                              ) {
                                return DropdownMenuItem<int>(
                                  value: staff['staff_id'] as int?,
                                  child: Text(staff['name'] as String? ?? ''),
                                );
                              }).toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedStaffId = val),
                              decoration: const InputDecoration(
                                labelText: 'Select Staff',
                              ),
                              validator: (val) =>
                                  val == null ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              title: const Text('Month'),
                              subtitle: Text(
                                DateFormat('MMMM yyyy').format(_selectedMonth),
                              ),
                              trailing: const Icon(Icons.calendar_month),
                              onTap: _selectMonth,
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              controller: _amountController,
                              label: 'Salary Amount',
                              keyboardType: TextInputType.number,
                              validator: (val) {
                                if (val == null || val.isEmpty)
                                  return 'Required';
                                if (double.tryParse(val) == null)
                                  return 'Enter a valid number';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              controller: _notesController,
                              label: 'Notes (optional)',
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    onPressed: _generateSalary,
                                    text: _editingPayment == null
                                        ? 'Generate Salary'
                                        : 'Update Salary',
                                  ),
                                ),
                                if (_editingPayment != null)
                                  TextButton(
                                    onPressed: _clearForm,
                                    child: const Text('Cancel'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Salary History',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  payments.isEmpty
                      ? const Center(child: Text('No salary records'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: payments.length,
                          itemBuilder: (ctx, index) {
                            final payment = payments[index];
                            final staff = staffList.firstWhere(
                              (s) => s['staff_id'] == payment.staffId,
                              orElse: () => {'name': 'Unknown'},
                            );
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(staff['name']),
                                subtitle: Text(
                                  '${payment.month} - ${Formatters.formatCurrency(payment.amount)}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _editPayment(payment),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          _deletePayment(payment.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}
