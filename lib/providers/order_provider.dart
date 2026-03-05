// lib/providers/order_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/order_repo.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/order_item_model.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/enums/payment_status.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepo _orderRepo = OrderRepo();

  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  List<OrderItemModel> _currentOrderItems = [];
  bool _isLoading = false;
  String? _error;

  // Cache for order items
  final Map<int, List<OrderItemModel>> _itemsCache = {};

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  List<OrderItemModel> get currentOrderItems => _currentOrderItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get cached items if available
  List<OrderItemModel>? getCachedOrderItems(int orderId) {
    return _itemsCache[orderId];
  }

  // Fetch items for a specific order (and cache them)
  Future<List<OrderItemModel>> getOrderItems(int orderId) async {
    if (_itemsCache.containsKey(orderId)) {
      return _itemsCache[orderId]!;
    }
    try {
      final items = await _orderRepo.getOrderItems(orderId);
      _itemsCache[orderId] = items;
      return items;
    } catch (e) {
      _error = 'Failed to load order items: $e';
      return [];
    }
  }

  Future<void> loadOrdersForUser(int userId) async {
    _setLoading(true);
    try {
      _orders = await _orderRepo.getOrdersByUser(userId);
    } catch (e) {
      _error = 'Failed to load orders: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllOrders() async {
    _setLoading(true);
    try {
      _orders = await _orderRepo.getAllOrders();
    } catch (e) {
      _error = 'Failed to load orders: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadOrderDetails(int orderId) async {
    _setLoading(true);
    try {
      _currentOrder = await _orderRepo.getOrderById(orderId);
      _currentOrderItems = await getOrderItems(orderId);
    } catch (e) {
      _error = 'Failed to load order details: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<int> placeOrder(OrderModel order, List<OrderItemModel> items) async {
    _setLoading(true);
    _error = null;
    try {
      final orderId = await _orderRepo.createOrder(order, items);
      if (orderId > 0) {
        // Optionally reload orders
      }
      return orderId;
    } catch (e) {
      _error = 'Failed to place order: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOrderStatus(int orderId, OrderStatus status) async {
    _setLoading(true);
    try {
      await _orderRepo.updateOrderStatus(orderId, status);
      // Update local list
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index].orderStatus = status.name;
      }
      if (_currentOrder?.id == orderId) {
        _currentOrder?.orderStatus = status.name;
      }
    } catch (e) {
      _error = 'Failed to update order status: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePaymentStatus(int orderId, PaymentStatus status) async {
    _setLoading(true);
    try {
      await _orderRepo.updatePaymentStatus(orderId, status);
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index].paymentStatus = status.name;
      }
      if (_currentOrder?.id == orderId) {
        _currentOrder?.paymentStatus = status.name;
      }
    } catch (e) {
      _error = 'Failed to update payment status: $e';
    } finally {
      _setLoading(false);
    }
  }

  // ✅ FIXED: notifyListeners safely after build
  void _setLoading(bool value) {
    _isLoading = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Notify listeners after current build completes
      notifyListeners();
    });
  }

  void clearError() {
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}