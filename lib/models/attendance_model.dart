// lib/models/attendance_model.dart

import 'package:restaurant/core/enums/attendance_status.dart';

class AttendanceModel {
  int? id;
  int staffId;
  String date; // YYYY-MM-DD
  String? checkInTime; // HH:MM
  String? checkOutTime; // HH:MM
  String status; // present, absent, late, half_day
  String? remarks;

  AttendanceModel({
    this.id,
    required this.staffId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.remarks,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'],
      staffId: map['staff_id'],
      date: map['date'],
      checkInTime: map['check_in_time'],
      checkOutTime: map['check_out_time'],
      status: map['status'],
      remarks: map['remarks'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staff_id': staffId,
      'date': date,
      'check_in_time': checkInTime,
      'check_out_time': checkOutTime,
      'status': status,
      'remarks': remarks,
    };
  }

  AttendanceStatus get statusEnum => AttendanceStatus.fromString(status);
}