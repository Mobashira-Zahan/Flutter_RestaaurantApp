// lib/screens/admin/leave_requests_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/leave_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/models/leave_request_model.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';
import 'package:restaurant/widgets/common/loading_widget.dart';

class LeaveRequestsScreen extends StatefulWidget {
  const LeaveRequestsScreen({Key? key}) : super(key: key);

  @override
  State<LeaveRequestsScreen> createState() => _LeaveRequestsScreenState();
}

class _LeaveRequestsScreenState extends State<LeaveRequestsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<LeaveProvider>(context, listen: false).loadAllRequests();
      Provider.of<StaffProvider>(context, listen: false).loadStaff();
    });
  }

  String _getStaffName(int staffId, List<Map<String, dynamic>> staffList) {
    try {
      final staff = staffList.firstWhere((s) => s['staff_id'] == staffId,
          orElse: () => {'name': 'Unknown'});
      return staff['name'] ?? 'Unknown';
    } catch (e) {
      return 'Staff #$staffId';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _updateStatus(LeaveRequestModel request, String newStatus) async {
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    await leaveProvider.updateRequestStatus(request.id!, newStatus);
    // Optionally send notification to staff
    // NotificationService().notifyLeaveUpdate(request.staffId, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final staffProvider = Provider.of<StaffProvider>(context);
    final requests = leaveProvider.requests;
    final staffList = staffProvider.staffList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Requests'),
      ),
      drawer: const AppDrawer(role: 'admin'),
      body: leaveProvider.isLoading || staffProvider.isLoading
          ? const LoadingWidget(message: 'Loading requests...')
          : requests.isEmpty
              ? const Center(child: Text('No leave requests found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (ctx, index) {
                    final request = requests[index];
                    final staffName = _getStaffName(request.staffId, staffList);
                    final statusColor = _getStatusColor(request.status);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    staffName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: statusColor),
                                  ),
                                  child: Text(
                                    request.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'From: ${Formatters.formatDate(DateTime.parse(request.startDate))}',
                            ),
                            Text(
                              'To: ${Formatters.formatDate(DateTime.parse(request.endDate))}',
                            ),
                            if (request.reason != null && request.reason!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('Reason: ${request.reason}'),
                              ),
                            Text(
                              'Applied: ${Formatters.timeAgo(DateTime.parse(request.appliedAt))}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (request.reviewedAt != null)
                              Text(
                                'Reviewed: ${Formatters.formatDate(DateTime.parse(request.reviewedAt!))}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            if (request.status == 'pending')
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () => _updateStatus(request, 'approved'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: const Text('Approve'),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () => _updateStatus(request, 'rejected'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: const Text('Reject'),
                                    ),
                                  ],
                                ),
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