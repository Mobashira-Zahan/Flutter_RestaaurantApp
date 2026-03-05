// lib/data/repositories/delivery_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/delivery_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/delivery_status.dart';

class DeliveryRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createDelivery(DeliveryModel delivery) async {
    return await _dbHelper.insert(TableNames.deliveries, delivery.toMap());
  }

  Future<DeliveryModel?> getDeliveryByOrder(int orderId) async {
    final maps = await _dbHelper.query(
      TableNames.deliveries,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    if (maps.isNotEmpty) return DeliveryModel.fromMap(maps.first);
    return null;
  }

  Future<int> updateDeliveryStatus(int deliveryId, DeliveryStatus status) async {
    return await _dbHelper.update(
      TableNames.deliveries,
      {'delivery_status': status.name},
      'id = ?',
      [deliveryId],
    );
  }

  Future<int> assignDeliveryStaff(int deliveryId, int staffId) async {
    return await _dbHelper.update(
      TableNames.deliveries,
      {'assigned_staff_id': staffId},
      'id = ?',
      [deliveryId],
    );
  }
}