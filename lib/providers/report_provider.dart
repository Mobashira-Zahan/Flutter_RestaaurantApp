// lib/providers/report_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/report_repo.dart';

class ReportProvider extends ChangeNotifier {
  final ReportRepo _reportRepo = ReportRepo();

  Map<String, dynamic>? _salesSummary;
  List<Map<String, dynamic>> _popularItems = [];
  Map<String, int> _ordersByStatus = {};
  List<Map<String, dynamic>> _dailySales = [];
  List<Map<String, dynamic>> _staffAttendanceReport = [];
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get salesSummary => _salesSummary;
  List<Map<String, dynamic>> get popularItems => _popularItems;
  Map<String, int> get ordersByStatus => _ordersByStatus;
  List<Map<String, dynamic>> get dailySales => _dailySales;
  List<Map<String, dynamic>> get staffAttendanceReport => _staffAttendanceReport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSalesSummary(DateTime start, DateTime end) async {
    _setLoading(true);
    try {
      _salesSummary = await _reportRepo.getSalesSummary(start, end);
    } catch (e) {
      _error = 'Failed to load sales summary: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPopularItems({int limit = 10}) async {
    _setLoading(true);
    try {
      _popularItems = await _reportRepo.getPopularItems(limit: limit);
    } catch (e) {
      _error = 'Failed to load popular items: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadOrdersByStatus() async {
    _setLoading(true);
    try {
      _ordersByStatus = await _reportRepo.getOrdersByStatus();
    } catch (e) {
      _error = 'Failed to load orders by status: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadDailySales(int year, int month) async {
    _setLoading(true);
    try {
      _dailySales = await _reportRepo.getDailySales(year, month);
    } catch (e) {
      _error = 'Failed to load daily sales: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadStaffAttendanceReport(int year, int month) async {
    _setLoading(true);
    try {
      _staffAttendanceReport = await _reportRepo.getStaffAttendanceReport(year, month);
    } catch (e) {
      _error = 'Failed to load staff attendance report: $e';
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