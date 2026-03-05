// lib/core/enums/attendance_status.dart

enum AttendanceStatus {
  present,
  absent,
  late,
  halfDay;

  String get displayName {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.halfDay:
        return 'Half Day';
    }
  }

  static AttendanceStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return AttendanceStatus.present;
      case 'absent':
        return AttendanceStatus.absent;
      case 'late':
        return AttendanceStatus.late;
      case 'halfday':
      case 'half_day':
        return AttendanceStatus.halfDay;
      default:
        return AttendanceStatus.absent;
    }
  }

  String toJson() => name;
}
