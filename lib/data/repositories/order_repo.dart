// lib/data/repositories/order_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/order_item_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/enums/payment_status.dart';

class OrderRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Create a new order with its items (transaction)
  Future<int> createOrder(OrderModel order, List<OrderItemModel> items) async {
    return await _dbHelper.database.then((db) async {
      return await db.transaction((txn) async {
        // Insert order
        final orderId = await txn.insert(TableNames.orders, order.toMap());
        // Insert order items with order_id
        for (var item in items) {
          item.orderId = orderId;
          await txn.insert(TableNames.orderItems, item.toMap());
        }
        return orderId;
      });
    });
  }

  // Get orders by user
  Future<List<OrderModel>> getOrdersByUser(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.orders,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'order_date DESC',
    );
    return maps.map((map) => OrderModel.fromMap(map)).toList();
  }

  // Get all orders (admin)
  Future<List<OrderModel>> getAllOrders() async {
    final maps = await _dbHelper.queryAll(TableNames.orders);
    return maps.map((map) => OrderModel.fromMap(map)).toList();
  }

  // Get order by id
  Future<OrderModel?> getOrderById(int orderId) async {
    final maps = await _dbHelper.query(
      TableNames.orders,
      where: 'id = ?',
      whereArgs: [orderId],
    );
    if (maps.isNotEmpty) return OrderModel.fromMap(maps.first);
    return null;
  }

  // Get order items for an order
  Future<List<OrderItemModel>> getOrderItems(int orderId) async {
    final maps = await _dbHelper.query(
      TableNames.orderItems,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return maps.map((map) => OrderItemModel.fromMap(map)).toList();
  }

  // Update order status
  Future<int> updateOrderStatus(int orderId, OrderStatus status) async {
    return await _dbHelper.update(
      TableNames.orders,
      {'order_status': status.name},
      'id = ?',
      [orderId],
    );
  }

  // Update payment status
  Future<int> updatePaymentStatus(int orderId, PaymentStatus status) async {
    return await _dbHelper.update(
      TableNames.orders,
      {'payment_status': status.name},
      'id = ?',
      [orderId],
    );
  }
}