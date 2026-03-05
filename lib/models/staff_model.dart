// lib/models/staff_model.dart

import 'package:restaurant/core/enums/staff_role.dart';

class StaffModel {
  int? id;
  int userId;
  String staffRole; // manager, waiter, chef, delivery
  double? salary;
  String joiningDate;
  String? shiftStart; // HH:MM
  String? shiftEnd; // HH:MM

  StaffModel({
    this.id,
    required this.userId,
    required this.staffRole,
    this.salary,
    required this.joiningDate,
    this.shiftStart,
    this.shiftEnd,
  });

  factory StaffModel.fromMap(Map<String, dynamic> map) {
    return StaffModel(
      id: map['id'],
      userId: map['user_id'],
      staffRole: map['staff_role'],
      salary: map['salary'],
      joiningDate: map['joining_date'],
      shiftStart: map['shift_start'],
      shiftEnd: map['shift_end'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'staff_role': staffRole,
      'salary': salary,
      'joining_date': joiningDate,
      'shift_start': shiftStart,
      'shift_end': shiftEnd,
    };
  }

  StaffRole get staffRoleEnum => StaffRole.fromString(staffRole);
}