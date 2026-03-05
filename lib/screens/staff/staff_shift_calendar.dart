// lib/screens/staff/staff_shift_calendar.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:intl/intl.dart';
import 'package:restaurant/widgets/common/app_drawer.dart';

class StaffShiftCalendar extends StatefulWidget {
  const StaffShiftCalendar({Key? key}) : super(key: key);

  @override
  State<StaffShiftCalendar> createState() => _StaffShiftCalendarState();
}

class _StaffShiftCalendarState extends State<StaffShiftCalendar> {
  DateTime _focusedMonth = DateTime.now();
  Map<DateTime, String> _shifts = {}; // will be populated from staff data
  String? _shiftStart;
  String? _shiftEnd;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStaffShift();
  }

  Future<void> _loadStaffShift() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final staffProvider = Provider.of<StaffProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;

    if (userId != null) {
      // Ensure staff list is loaded
      if (staffProvider.staffList.isEmpty) {
        await staffProvider.loadStaff();
      }

      // ✅ Find staff record with matching user_id safely
      final staffRecord = staffProvider.staffList.firstWhere(
        (s) => s['user_id'] == userId,
        orElse: () => {},
      );

      if (staffRecord.isNotEmpty) {
        setState(() {
          _shiftStart =
              staffRecord['shift_start'] ?? '09:00'; // default if null
          _shiftEnd = staffRecord['shift_end'] ?? '17:00'; // default if null
          _isLoading = false;

          // Generate shifts for the month (assuming same shift every day)
          _generateShiftsForMonth(_focusedMonth);
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _generateShiftsForMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final Map<DateTime, String> shifts = {};

    if (_shiftStart != null && _shiftEnd != null) {
      for (int i = 1; i <= lastDay.day; i++) {
        final date = DateTime(month.year, month.month, i);
        // ✅ Use consistent DateTime without time part to avoid map mismatch
        final dateKey = DateTime(date.year, date.month, date.day);
        shifts[dateKey] = '$_shiftStart - $_shiftEnd';
      }
    }

    setState(() {
      _shifts = shifts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shift Calendar')),
      drawer: const AppDrawer(role: 'staff'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _shiftStart == null || _shiftEnd == null
          ? const Center(
              child: Text('No shift assigned. Please contact manager.'),
            )
          : Column(
              children: [
                // Month selector
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(
                              _focusedMonth.year,
                              _focusedMonth.month - 1,
                            );
                            _generateShiftsForMonth(_focusedMonth);
                          });
                        },
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedMonth),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(
                              _focusedMonth.year,
                              _focusedMonth.month + 1,
                            );
                            _generateShiftsForMonth(_focusedMonth);
                          });
                        },
                      ),
                    ],
                  ),
                ),
                // Weekday headers
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const Divider(),
                // Calendar grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: _getDaysInMonth(_focusedMonth).length,
                    itemBuilder: (ctx, index) {
                      final day = _getDaysInMonth(_focusedMonth)[index];
                      if (day == null) {
                        return Container(); // empty cell
                      }
                      final date = DateTime(
                        _focusedMonth.year,
                        _focusedMonth.month,
                        day,
                      );
                      final shift = _shifts[date];
                      return Card(
                        color: shift != null ? Colors.blue.shade50 : null,
                        child: InkWell(
                          onTap: () {
                            if (shift != null) {
                              _showShiftDetails(day, shift);
                            }
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day.toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (shift != null)
                                const Text(
                                  'Shift',
                                  style: TextStyle(fontSize: 10),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Shift info footer
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Your shift: $_shiftStart - $_shiftEnd',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  List<int?> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final firstWeekday = firstDay.weekday; // Monday = 1, Sunday = 7
    final totalDays = lastDay.day;

    // ✅ make the list growable so add() works
    List<int?> days = List<int?>.filled(firstWeekday - 1, null, growable: true);
    for (int i = 1; i <= totalDays; i++) {
      days.add(i);
    }

    // Fill remaining to complete weeks (optional)
    while (days.length % 7 != 0) {
      days.add(null);
    }

    return days;
  }

  void _showShiftDetails(int day, String shift) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Shift on $day ${DateFormat('MMMM yyyy').format(_focusedMonth)}',
        ),
        content: Text(shift),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
