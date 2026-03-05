// lib/providers/payment_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/payment_repo.dart';
import 'package:restaurant/models/payment_model.dart';
import 'package:restaurant/core/enums/payment_status.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentRepo _paymentRepo = PaymentRepo();

  PaymentModel? _currentPayment;
  List<PaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;

  PaymentModel? get currentPayment => _currentPayment;
  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPaymentForOrder(int orderId) async {
    _setLoading(true);
    try {
      _currentPayment = await _paymentRepo.getPaymentByOrder(orderId);
    } catch (e) {
      _error = 'Failed to load payment: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllPayments() async {
    _setLoading(true);
    try {
      _payments = await _paymentRepo.getAllPayments();
    } catch (e) {
      _error = 'Failed to load payments: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<int> createPayment(PaymentModel payment) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _paymentRepo.createPayment(payment);
      if (id > 0) {
        payment.id = id;
        _currentPayment = payment;
        _payments.add(payment);
      }
      return id;
    } catch (e) {
      _error = 'Failed to create payment: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePaymentStatus(int paymentId, PaymentStatus status) async {
    _setLoading(true);
    try {
      await _paymentRepo.updatePaymentStatus(paymentId, status);
      if (_currentPayment?.id == paymentId) {
        _currentPayment?.paymentStatus = status.name;
      }
      final index = _payments.indexWhere((p) => p.id == paymentId);
      if (index != -1) {
        _payments[index].paymentStatus = status.name;
      }
    } catch (e) {
      _error = 'Failed to update payment status: $e';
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