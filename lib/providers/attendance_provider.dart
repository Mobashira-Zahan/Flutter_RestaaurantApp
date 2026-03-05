// lib/providers/attendance_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/attendance_repo.dart';
import 'package:restaurant/models/attendance_model.dart';
import 'package:restaurant/core/enums/attendance_status.dart';

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepo _attendanceRepo = AttendanceRepo();

  List<AttendanceModel> _attendanceHistory = [];
  AttendanceModel? _todayAttendance;
  bool _isLoading = false;
  String? _error;

  List<AttendanceModel> get attendanceHistory => _attendanceHistory;
  AttendanceModel? get todayAttendance => _todayAttendance;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // For staff: load own attendance
  Future<void> loadMyAttendance(int staffId) async {
    _setLoading(true);
    try {
      _attendanceHistory = await _attendanceRepo.getAttendanceHistory(staffId);
      _todayAttendance = await _attendanceRepo.getTodaysAttendance(staffId);
    } catch (e) {
      _error = 'Failed to load attendance: $e';
    } finally {
      _setLoading(false);
    }
  }

  // For admin: load all attendance
  Future<void> loadAllAttendance() async {
    _setLoading(true);
    try {
      _attendanceHistory = await _attendanceRepo.getAllAttendance();
      // todayAttendance not applicable for admin overview
    } catch (e) {
      _error = 'Failed to load all attendance: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> checkIn(AttendanceModel attendance) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _attendanceRepo.checkIn(attendance);
      if (id > 0) {
        attendance.id = id;
        _todayAttendance = attendance;
        _attendanceHistory.insert(0, attendance);
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Check-in failed: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> checkOut(int attendanceId, String checkOutTime) async {
    _setLoading(true);
    _error = null;
    try {
      await _attendanceRepo.checkOut(attendanceId, checkOutTime);
      if (_todayAttendance?.id == attendanceId) {
        _todayAttendance?.checkOutTime = checkOutTime;
        // Update status if needed
      }
      // Update in history list
      final index = _attendanceHistory.indexWhere((a) => a.id == attendanceId);
      if (index != -1) {
        _attendanceHistory[index].checkOutTime = checkOutTime;
      }
      return true;
    } catch (e) {
      _error = 'Check-out failed: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}