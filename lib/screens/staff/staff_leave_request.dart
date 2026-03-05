// lib/screens/staff/staff_leave_request.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/leave_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/models/leave_request_model.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:restaurant/widgets/common/custom_textfield.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:intl/intl.dart';

class StaffLeaveRequestScreen extends StatefulWidget {
  const StaffLeaveRequestScreen({Key? key}) : super(key: key);

  @override
  State<StaffLeaveRequestScreen> createState() => _StaffLeaveRequestScreenState();
}

class _StaffLeaveRequestScreenState extends State<StaffLeaveRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  int? _staffId;

  @override
  void initState() {
    super.initState();
    _loadStaffId();
    Future.microtask(() {
      if (_staffId != null) {
        Provider.of<LeaveProvider>(context, listen: false).loadRequestsForStaff(_staffId!);
      }
    });
  }

  Future<void> _loadStaffId() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;
    if (userId != null) {
      final staffProvider = Provider.of<StaffProvider>(context, listen: false);
      await staffProvider.loadStaff();
      final staff = staffProvider.staffList.firstWhere(
        (s) => s['user_id'] == userId,
        orElse: () => {},
      );
      if (staff.isNotEmpty) {
        setState(() {
          _staffId = staff['staff_id'];
        });
      }
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_staffId == null) return;

    final request = LeaveRequestModel(
      staffId: _staffId!,
      startDate: DateFormat('yyyy-MM-dd').format(_startDate),
      endDate: DateFormat('yyyy-MM-dd').format(_endDate),
      reason: _reasonController.text.isEmpty ? null : _reasonController.text,
      status: 'pending',
      appliedAt: DateTime.now().toIso8601String(),
    );

    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    final id = await leaveProvider.createRequest(request);
    if (id > 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Leave request submitted')),
        );
        _reasonController.clear();
        setState(() {
          _startDate = DateTime.now();
          _endDate = DateTime.now().add(const Duration(days: 1));
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: ${leaveProvider.error ?? 'Unknown error'}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final requests = leaveProvider.requests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Request'),
      ),
      drawer: const AppDrawer(role: 'staff'),
      body: leaveProvider.isLoading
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
                        key: _formKey,
                        child: Column(
                          children: [
                            ListTile(
                              title: const Text('Start Date'),
                              subtitle: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
                              trailing: const Icon(Icons.calendar_today),
                              onTap: _selectStartDate,
                            ),
                            ListTile(
                              title: const Text('End Date'),
                              subtitle: Text(DateFormat('yyyy-MM-dd').format(_endDate)),
                              trailing: const Icon(Icons.calendar_today),
                              onTap: _selectEndDate,
                            ),
                            CustomTextField(
                              controller: _reasonController,
                              label: 'Reason (optional)',
                              maxLines: 3,
                            ),
                            const SizedBox(height: 16),
                            AppButton(
                              onPressed: _submitRequest,
                              text: 'Submit Request',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Your Leave Requests',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  requests.isEmpty
                      ? const Center(child: Text('No requests yet'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: requests.length,
                          itemBuilder: (ctx, index) {
                            final req = requests[index];
                            Color statusColor = req.status == 'approved'
                                ? Colors.green
                                : req.status == 'rejected'
                                    ? Colors.red
                                    : Colors.orange;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(
                                  '${req.startDate} to ${req.endDate}',
                                ),
                                subtitle: req.reason != null ? Text(req.reason!) : null,
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    req.status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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