// lib/providers/salary_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/salary_repo.dart';
import 'package:restaurant/models/salary_payment_model.dart';

class SalaryProvider extends ChangeNotifier {
  final SalaryRepo _salaryRepo = SalaryRepo();
  List<SalaryPaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;

  List<SalaryPaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load payments only for a specific staff
  Future<void> loadPaymentsForStaff(int staffId) async {
    _setLoading(true);
    _error = null; // clear previous errors
    notifyListeners(); // ensure UI updates for loading state

    try {
      final data = await _salaryRepo.getPaymentsByStaff(staffId);
      _payments = data;
      notifyListeners(); // notify UI after data load
    } catch (e) {
      _error = 'Failed to load salary payments: $e';
      notifyListeners(); // notify UI on error
    } finally {
      _setLoading(false);
    }
  }

  /// Load all payments (admin)
  Future<void> loadAllPayments() async {
    _setLoading(true);
    _error = null;
    notifyListeners();

    try {
      final data = await _salaryRepo.getAllPayments();
      _payments = data;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load salary payments: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Generate new salary payment and refresh staff data
  Future<int> generatePayment(SalaryPaymentModel payment) async {
    _setLoading(true);
    _error = null;
    notifyListeners();

    try {
      final id = await _salaryRepo.createPayment(payment);
      if (id > 0) {
        payment.id = id;
        _payments.add(payment);
        notifyListeners(); // update UI after adding new payment

        // ✅ Refresh staff-specific payments immediately
        await loadPaymentsForStaff(payment.staffId);
      }
      return id;
    } catch (e) {
      _error = 'Failed to generate payment: $e';
      notifyListeners();
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing salary payment
  Future<void> updateSalary(SalaryPaymentModel updatedPayment) async {
    _setLoading(true);
    try {
      await _salaryRepo.updatePayment(updatedPayment);
      final index = _payments.indexWhere((p) => p.id == updatedPayment.id);
      if (index != -1) {
        _payments[index] = updatedPayment;
        notifyListeners(); // update UI after modification
      }
    } catch (e) {
      _error = 'Failed to update salary: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a salary payment by ID
  Future<void> deleteSalary(int paymentId) async {
    _setLoading(true);
    try {
      await _salaryRepo.deletePayment(paymentId);
      _payments.removeWhere((p) => p.id == paymentId);
      notifyListeners(); // update UI after removal
    } catch (e) {
      _error = 'Failed to delete salary: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Internal loading setter
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
