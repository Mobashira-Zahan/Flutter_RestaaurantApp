// lib/data/repositories/notification_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/notification_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class NotificationRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createNotification(NotificationModel notification) async {
    return await _dbHelper.insert(TableNames.notifications, notification.toMap());
  }

  Future<List<NotificationModel>> getNotificationsForUser(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.notifications,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  Future<int> markAsRead(int notificationId) async {
    return await _dbHelper.update(
      TableNames.notifications,
      {'is_read': 1},
      'id = ?',
      [notificationId],
    );
  }

  Future<int> markAllAsRead(int userId) async {
    return await _dbHelper.update(
      TableNames.notifications,
      {'is_read': 1},
      'user_id = ? AND is_read = 0',
      [userId],
    );
  }

  Future<int> deleteNotification(int notificationId) async {
    return await _dbHelper.delete(
      TableNames.notifications,
      'id = ?',
      [notificationId],
    );
  }

  Future<int> getUnreadCount(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.notifications,
      where: 'user_id = ? AND is_read = 0',
      whereArgs: [userId],
    );
    return maps.length;
  }
}