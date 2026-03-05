// lib/screens/admin/attendance_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/attendance_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/core/enums/attendance_status.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';
  AttendanceStatus? _selectedStatus;
  bool _showSummary = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<AttendanceProvider>(context, listen: false).loadAllAttendance();
      Provider.of<StaffProvider>(context, listen: false).loadStaff();
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _getStaffName(int staffId, List<Map<String, dynamic>> staffList) {
    try {
      final staff = staffList.firstWhere((s) => s['id'] == staffId);
      return staff['name'] ?? 'Unknown';
    } catch (e) {
      return 'Staff #$staffId';
    }
  }

  Map<String, int> _getSummary(List<dynamic> attendanceList) {
    int present = 0, absent = 0, late = 0, halfDay = 0;
    for (var att in attendanceList) {
      if (att.status == AttendanceStatus.present.name) present++;
      else if (att.status == AttendanceStatus.absent.name) absent++;
      else if (att.status == AttendanceStatus.late.name) late++;
      else if (att.status == AttendanceStatus.halfDay.name) halfDay++;
    }
    return {
      'present': present,
      'absent': absent,
      'late': late,
      'halfDay': halfDay,
    };
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final staffProvider = Provider.of<StaffProvider>(context);
    final attendanceList = attendanceProvider.attendanceHistory;
    final staffList = staffProvider.staffList;

    // Filter by selected date
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    var filteredList = attendanceList.where((att) => att.date == dateStr).toList();

    // Filter by search query (staff name)
    if (_searchQuery.isNotEmpty) {
      filteredList = filteredList.where((att) {
        final staffName = _getStaffName(att.staffId, staffList).toLowerCase();
        return staffName.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Filter by status
    if (_selectedStatus != null) {
      filteredList = filteredList.where((att) => att.status == _selectedStatus!.name).toList();
    }

    final summary = _getSummary(filteredList);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
        ],
      ),
      body: attendanceProvider.isLoading || staffProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Date display and filter chip
                Container(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected Date:',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.formatDate(_selectedDate),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Chip(
                        label: Text('Total: ${filteredList.length}'),
                        backgroundColor: Colors.blue.shade100,
                      ),
                    ],
                  ),
                ),

                // Search and filter bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search by staff name...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButton<AttendanceStatus?>(
                          hint: const Text('Status'),
                          value: _selectedStatus,
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('All'),
                            ),
                            ...AttendanceStatus.values.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status.displayName),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value;
                            });
                          },
                          underline: const SizedBox(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Summary cards
                if (_showSummary)
                  Container(
                    height: 100,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildSummaryCard('Present', summary['present']!, Colors.green),
                        _buildSummaryCard('Absent', summary['absent']!, Colors.red),
                        _buildSummaryCard('Late', summary['late']!, Colors.orange),
                        _buildSummaryCard('Half Day', summary['halfDay']!, Colors.amber),
                      ],
                    ),
                  ),

                // Toggle summary visibility
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Show Summary'),
                    Switch(
                      value: _showSummary,
                      onChanged: (val) {
                        setState(() {
                          _showSummary = val;
                        });
                      },
                    ),
                  ],
                ),

                const Divider(),

                // Attendance list
                Expanded(
                  child: filteredList.isEmpty
                      ? const Center(child: Text('No attendance records for this date'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredList.length,
                          itemBuilder: (ctx, index) {
                            final att = filteredList[index];
                            final staffName = _getStaffName(att.staffId, staffList);
                            final statusColor = att.statusEnum == AttendanceStatus.present
                                ? Colors.green
                                : att.statusEnum == AttendanceStatus.absent
                                    ? Colors.red
                                    : att.statusEnum == AttendanceStatus.late
                                        ? Colors.orange
                                        : Colors.amber;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: statusColor.withOpacity(0.2),
                                  child: Icon(
                                    att.statusEnum == AttendanceStatus.present
                                        ? Icons.check_circle
                                        : att.statusEnum == AttendanceStatus.absent
                                            ? Icons.cancel
                                            : Icons.access_time,
                                    color: statusColor,
                                  ),
                                ),
                                title: Text(staffName),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Date: ${att.date}'),
                                    if (att.checkInTime != null)
                                      Text('Check-in: ${att.checkInTime}'),
                                    if (att.checkOutTime != null)
                                      Text('Check-out: ${att.checkOutTime}'),
                                  ],
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    att.status,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                isThreeLine: true,
                                onTap: () {
                                  // Show details dialog
                                  _showAttendanceDetails(att, staffName);
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryCard(String label, int count, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  void _showAttendanceDetails(attendance, String staffName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Attendance Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Staff: $staffName'),
            Text('Date: ${attendance.date}'),
            Text('Status: ${attendance.status}'),
            if (attendance.checkInTime != null)
              Text('Check-in: ${attendance.checkInTime}'),
            if (attendance.checkOutTime != null)
              Text('Check-out: ${attendance.checkOutTime}'),
            if (attendance.remarks != null)
              Text('Remarks: ${attendance.remarks}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}