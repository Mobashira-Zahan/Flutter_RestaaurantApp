// lib/providers/staff_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/staff_repo.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/models/staff_model.dart';

class StaffProvider extends ChangeNotifier {
  final StaffRepo _staffRepo = StaffRepo();

  List<Map<String, dynamic>> _staffList = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get staffList => _staffList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Always call this method after the first frame
  Future<void> loadStaff() async {
    _setLoading(true);
    try {
      _staffList = await _staffRepo.getAllStaffWithDetails();
    } catch (e) {
      _error = 'Failed to load staff: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addStaff(UserModel user, StaffModel staff) async {
    _setLoading(true);
    _error = null;
    try {
      final userId = await _staffRepo.addStaff(user, staff);
      if (userId > 0) {
        await loadStaff();
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to add staff: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateStaff(UserModel user, StaffModel staff) async {
    _setLoading(true);
    try {
      await _staffRepo.updateStaff(user, staff);
      await loadStaff();
    } catch (e) {
      _error = 'Failed to update staff: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteStaff(int userId) async {
    _setLoading(true);
    try {
      await _staffRepo.deleteStaff(userId);
      await loadStaff();
    } catch (e) {
      _error = 'Failed to delete staff: $e';
    } finally {
      _setLoading(false);
    }
  }

  // ✅ FIXED SAFE notifyListeners
  void _setLoading(bool value) {
    _isLoading = value;

    // If currently building, schedule after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasListeners) {
        notifyListeners();
      }
    });
  }

  void clearError() {
    _error = null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasListeners) {
        notifyListeners();
      }
    });
  }
}
