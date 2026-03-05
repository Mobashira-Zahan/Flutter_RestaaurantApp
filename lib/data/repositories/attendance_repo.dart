// lib/data/repositories/attendance_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/attendance_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/attendance_status.dart';

class AttendanceRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Check-in (create attendance record)
  Future<int> checkIn(AttendanceModel attendance) async {
    return await _dbHelper.insert(TableNames.attendance, attendance.toMap());
  }

  // Check-out (update existing record for today)
  Future<int> checkOut(int attendanceId, String checkOutTime) async {
    return await _dbHelper.update(
      TableNames.attendance,
      {'check_out_time': checkOutTime},
      'id = ?',
      [attendanceId],
    );
  }

  // Get today's attendance for a staff
  Future<AttendanceModel?> getTodaysAttendance(int staffId) async {
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD
    final maps = await _dbHelper.query(
      TableNames.attendance,
      where: 'staff_id = ? AND date = ?',
      whereArgs: [staffId, today],
    );
    if (maps.isNotEmpty) return AttendanceModel.fromMap(maps.first);
    return null;
  }

  // Get attendance history for a staff
  Future<List<AttendanceModel>> getAttendanceHistory(int staffId) async {
    final maps = await _dbHelper.query(
      TableNames.attendance,
      where: 'staff_id = ?',
      whereArgs: [staffId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }

  // Get all attendance for admin
  Future<List<AttendanceModel>> getAllAttendance() async {
    final maps = await _dbHelper.queryAll(TableNames.attendance);
    return maps.map((map) => AttendanceModel.fromMap(map)).toList();
  }
}