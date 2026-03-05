// lib/screens/staff/staff_salary_history.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/salary_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/core/utils/formatters.dart';

class StaffSalaryHistoryScreen extends StatefulWidget {
  const StaffSalaryHistoryScreen({Key? key}) : super(key: key);

  @override
  State<StaffSalaryHistoryScreen> createState() =>
      _StaffSalaryHistoryScreenState();
}

class _StaffSalaryHistoryScreenState extends State<StaffSalaryHistoryScreen> {
  int? _staffId;

  @override
  void initState() {
    super.initState();
    _loadStaffId();
  }

  Future<void> _loadStaffId() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;
      if (userId == null) return;

      final staffProvider = Provider.of<StaffProvider>(context, listen: false);

      // staff list load
      await staffProvider.loadStaff();

      // staff record find (null-safe fix)
      Map<String, dynamic>? staff;
      for (var s in staffProvider.staffList) {
        if (s['user_id'] == userId) {
          staff = s;
          break;
        }
      }

      if (staff != null) {
        // ✅ Fixed null-safety with type cast
        final staffId = staff['staff_id'];
        if (staffId is int) {
          setState(() {
            _staffId = staffId;
          });

          // salaryProvider কে await দিয়ে call, এবং UI refresh হবে
          final salaryProvider = Provider.of<SalaryProvider>(
            context,
            listen: false,
          );
          await salaryProvider.loadPaymentsForStaff(_staffId!);
        }
      }
    } catch (e) {
      debugPrint('Error loading staff salary history: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final salaryProvider = Provider.of<SalaryProvider>(context);
    final payments = salaryProvider.payments;

    return Scaffold(
      appBar: AppBar(title: const Text('Salary History')),
      drawer: const AppDrawer(role: 'staff'),
      body: salaryProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : payments.isEmpty
          ? const Center(child: Text('No salary records found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: payments.length,
              itemBuilder: (ctx, index) {
                final payment = payments[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.attach_money),
                    ),
                    title: Text(
                      'Salary for ${payment.month}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Amount: ${Formatters.formatCurrency(payment.amount)}',
                        ),
                        Text(
                          'Date: ${Formatters.formatDate(DateTime.parse(payment.paymentDate))}',
                        ),
                        if (payment.notes != null)
                          Text(
                            'Note: ${payment.notes}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
