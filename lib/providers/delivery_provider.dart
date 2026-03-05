// lib/providers/delivery_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/delivery_repo.dart';
import 'package:restaurant/models/delivery_model.dart';
import 'package:restaurant/core/enums/delivery_status.dart';

class DeliveryProvider extends ChangeNotifier {
  final DeliveryRepo _deliveryRepo = DeliveryRepo();

  DeliveryModel? _currentDelivery;
  List<DeliveryModel> _deliveries = [];
  bool _isLoading = false;
  String? _error;

  DeliveryModel? get currentDelivery => _currentDelivery;
  List<DeliveryModel> get deliveries => _deliveries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDeliveryForOrder(int orderId) async {
    _setLoading(true);
    try {
      _currentDelivery = await _deliveryRepo.getDeliveryByOrder(orderId);
    } catch (e) {
      _error = 'Failed to load delivery: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Admin: load all deliveries if needed
  Future<void> loadAllDeliveries() async {
    // Not implemented in repo; can add later if needed.
  }

  Future<int> createDelivery(DeliveryModel delivery) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _deliveryRepo.createDelivery(delivery);
      if (id > 0) {
        delivery.id = id;
        _currentDelivery = delivery;
        if (_deliveries.isNotEmpty) _deliveries.add(delivery);
      }
      return id;
    } catch (e) {
      _error = 'Failed to create delivery: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateDeliveryStatus(int deliveryId, DeliveryStatus status) async {
    _setLoading(true);
    try {
      await _deliveryRepo.updateDeliveryStatus(deliveryId, status);
      if (_currentDelivery?.id == deliveryId) {
        _currentDelivery?.deliveryStatus = status.name;
      }
      final index = _deliveries.indexWhere((d) => d.id == deliveryId);
      if (index != -1) {
        _deliveries[index].deliveryStatus = status.name;
      }
    } catch (e) {
      _error = 'Failed to update delivery status: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> assignStaff(int deliveryId, int staffId) async {
    _setLoading(true);
    try {
      await _deliveryRepo.assignDeliveryStaff(deliveryId, staffId);
      if (_currentDelivery?.id == deliveryId) {
        _currentDelivery?.assignedStaffId = staffId;
      }
      final index = _deliveries.indexWhere((d) => d.id == deliveryId);
      if (index != -1) {
        _deliveries[index].assignedStaffId = staffId;
      }
    } catch (e) {
      _error = 'Failed to assign staff: $e';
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