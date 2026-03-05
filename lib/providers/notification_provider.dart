// lib/providers/notification_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/notification_repo.dart';
import 'package:restaurant/models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepo _notificationRepo = NotificationRepo();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadNotifications(int userId) async {
    _setLoading(true);
    try {
      _notifications = await _notificationRepo.getNotificationsForUser(userId);
      _unreadCount = await _notificationRepo.getUnreadCount(userId);
    } catch (e) {
      _error = 'Failed to load notifications: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      await _notificationRepo.markAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index].isRead = 1;
        _unreadCount = _notifications.where((n) => n.isRead == 0).length;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark as read: $e';
    }
  }

  Future<void> markAllAsRead(int userId) async {
    try {
      await _notificationRepo.markAllAsRead(userId);
      for (var n in _notifications) {
        n.isRead = 1;
      }
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark all as read: $e';
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    try {
      await _notificationRepo.deleteNotification(notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      _unreadCount = _notifications.where((n) => n.isRead == 0).length;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete notification: $e';
    }
  }

  Future<void> addNotification(NotificationModel notification) async {
    try {
      final id = await _notificationRepo.createNotification(notification);
      if (id > 0) {
        notification.id = id;
        _notifications.insert(0, notification);
        if (notification.isRead == 0) _unreadCount++;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to add notification: $e';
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