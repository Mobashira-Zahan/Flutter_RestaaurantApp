// lib/widgets/staff/attendance_tile.dart

import 'package:flutter/material.dart';
import 'package:restaurant/models/attendance_model.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/core/enums/attendance_status.dart';
import 'package:restaurant/core/design/app_colors.dart';
import 'package:restaurant/core/utils/formatters.dart';

class AttendanceTile extends StatelessWidget {
  final AttendanceModel attendance;
  final UserModel? staffUser; // optional, if you want to show staff name
  final VoidCallback? onTap;

  const AttendanceTile({
    Key? key,
    required this.attendance,
    this.staffUser,
    this.onTap,
  }) : super(key: key);

  Color _getStatusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return AppColors.success;
      case AttendanceStatus.absent:
        return AppColors.error;
      case AttendanceStatus.late:
        return AppColors.warning;
      case AttendanceStatus.halfDay:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Icons.check_circle;
      case AttendanceStatus.absent:
        return Icons.cancel;
      case AttendanceStatus.late:
        return Icons.access_time;
      case AttendanceStatus.halfDay:
        return Icons.access_time_filled;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = attendance.statusEnum;
    final statusColor = _getStatusColor(status);
    final date = DateTime.parse(attendance.date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(
            _getStatusIcon(status),
            color: statusColor,
          ),
        ),
        title: staffUser != null
            ? Text(staffUser!.name)
            : Text('Staff ID: ${attendance.staffId}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Formatters.formatDate(date)),
            if (attendance.checkInTime != null || attendance.checkOutTime != null)
              Text(
                'In: ${attendance.checkInTime ?? '-'}  Out: ${attendance.checkOutTime ?? '-'}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor),
          ),
          child: Text(
            status.displayName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}