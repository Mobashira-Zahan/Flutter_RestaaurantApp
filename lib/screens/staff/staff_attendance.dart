// lib/screens/staff/staff_attendance.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/attendance_provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/models/attendance_model.dart';
import 'package:restaurant/core/enums/attendance_status.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:restaurant/widgets/common/app_button.dart';
import 'package:intl/intl.dart';

class StaffAttendance extends StatefulWidget {
  const StaffAttendance({Key? key}) : super(key: key);

  @override
  State<StaffAttendance> createState() => _StaffAttendanceState();
}

class _StaffAttendanceState extends State<StaffAttendance> {
  int? _staffId;
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadStaffId();
  }

  Future<void> _loadStaffId() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;
    if (userId != null) {
      final staffProvider = Provider.of<StaffProvider>(context, listen: false);
      await staffProvider.loadStaff(); // ensure staff list loaded
      // staffList now contains staff_id and user_id
      final staff = staffProvider.staffList.firstWhere(
        (s) => s['user_id'] == userId, // find by user_id
        orElse: () => {},
      );
      if (staff.isNotEmpty) {
        setState(() {
          _staffId = staff['staff_id']; // get staff_id from map
        });
        if (_staffId != null) {
          Provider.of<AttendanceProvider>(context, listen: false)
              .loadMyAttendance(_staffId!);
        }
      } else {
        // If staff not found (maybe admin logged in)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Staff record not found')),
        );
      }
    }
  }

  Future<void> _checkIn() async {
    if (_staffId == null) return;
    final attendance = AttendanceModel(
      staffId: _staffId!,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      checkInTime: DateFormat('HH:mm').format(DateTime.now()),
      status: AttendanceStatus.present.name,
    );
    final success = await Provider.of<AttendanceProvider>(context, listen: false)
        .checkIn(attendance);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in successful')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Check-in failed: ${Provider.of<AttendanceProvider>(context, listen: false).error ?? ''}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _checkOut() async {
    if (_staffId == null) return;
    final todayAtt = Provider.of<AttendanceProvider>(context, listen: false).todayAttendance;
    if (todayAtt != null && todayAtt.id != null) {
      final checkOutTime = DateFormat('HH:mm').format(DateTime.now());
      final success = await Provider.of<AttendanceProvider>(context, listen: false)
          .checkOut(todayAtt.id!, checkOutTime);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check-out successful')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-out failed: ${Provider.of<AttendanceProvider>(context, listen: false).error ?? ''}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final today = attendanceProvider.todayAttendance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              final picked = await showDatePicker(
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
                if (_staffId != null) {
                  attendanceProvider.loadMyAttendance(_staffId!);
                }
              }
            },
          ),
        ],
      ),
      body: attendanceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Today's attendance card
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Today',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        if (today != null)
                          Column(
                            children: [
                              ListTile(
                                leading: Icon(
                                  today.statusEnum == AttendanceStatus.present
                                      ? Icons.check_circle
                                      : Icons.access_time,
                                  color: today.statusEnum == AttendanceStatus.present
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                title: Text('Status: ${today.status}'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (today.checkInTime != null)
                                      Text('Check-in: ${today.checkInTime}'),
                                    if (today.checkOutTime != null)
                                      Text('Check-out: ${today.checkOutTime}'),
                                  ],
                                ),
                              ),
                              if (today.checkOutTime == null)
                                AppButton(
                                  onPressed: _checkOut,
                                  text: 'Check Out',
                                ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              const Text('Not checked in yet'),
                              const SizedBox(height: 8),
                              AppButton(
                                onPressed: _checkIn,
                                text: 'Check In',
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                // Monthly history
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'History for ${DateFormat('MMMM yyyy').format(_selectedMonth)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: attendanceProvider.attendanceHistory.isEmpty
                              ? const Center(child: Text('No records for this month'))
                              : ListView.builder(
                                  itemCount: attendanceProvider.attendanceHistory.length,
                                  itemBuilder: (ctx, index) {
                                    final att = attendanceProvider.attendanceHistory[index];
                                    // Filter by month
                                    if (!att.date.startsWith(DateFormat('yyyy-MM').format(_selectedMonth))) {
                                      return const SizedBox.shrink();
                                    }
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: att.statusEnum == AttendanceStatus.present
                                              ? Colors.green
                                              : att.statusEnum == AttendanceStatus.late
                                                  ? Colors.orange
                                                  : Colors.red,
                                          child: Icon(
                                            att.statusEnum == AttendanceStatus.present
                                                ? Icons.check
                                                : att.statusEnum == AttendanceStatus.late
                                                    ? Icons.access_time
                                                    : Icons.close,
                                            color: Colors.white,
                                          ),
                                        ),
                                        title: Text('Date: ${att.date}'),
                                        subtitle: Text(
                                          'In: ${att.checkInTime ?? '-'}  Out: ${att.checkOutTime ?? '-'}',
                                        ),
                                        trailing: Text(att.status),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}