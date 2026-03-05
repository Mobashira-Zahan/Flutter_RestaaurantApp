// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzData;
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications
  Future<void> init() async {
    // Initialize timezone
    tzData.initializeTimeZones();

    // Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        debugPrint('Notification tapped: ${response.payload}');
        // Navigate based on payload if needed
      },
    );

    // Request permissions for iOS
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Show a simple notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'restaurant_channel',
          'Restaurant Notifications',
          channelDescription: 'Notifications for restaurant app',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  /// Show scheduled notification (fixed for v15.1.3)
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'restaurant_scheduled_channel',
      'Scheduled Notifications',
      channelDescription: 'Scheduled reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // ✅ fixed: use androidScheduleMode instead of deprecated androidAllowWhileIdle
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  // Convenience methods for restaurant app

  /// Notify new order (for kitchen/staff)
  Future<void> notifyNewOrder(int orderId, String orderNumber) async {
    await showNotification(
      id: orderId,
      title: 'New Order',
      body: 'Order #$orderNumber has been placed.',
      payload: 'order_$orderId',
    );
  }

  /// Notify order status update (for user)
  Future<void> notifyOrderStatusUpdate(
    int orderId,
    String orderNumber,
    String status,
  ) async {
    await showNotification(
      id: orderId + 1000,
      title: 'Order Update',
      body: 'Order #$orderNumber is now $status.',
      payload: 'order_$orderId',
    );
  }

  /// Notify delivery status update (for user)
  Future<void> notifyDeliveryUpdate(int deliveryId, String status) async {
    await showNotification(
      id: deliveryId + 2000,
      title: 'Delivery Update',
      body: 'Your delivery is now $status.',
      payload: 'delivery_$deliveryId',
    );
  }

  /// Schedule attendance reminder (for staff)
  Future<void> scheduleAttendanceReminder(DateTime time, int staffId) async {
    await scheduleNotification(
      id: staffId + 3000,
      title: 'Attendance Reminder',
      body: 'Please check-in for your shift today.',
      scheduledTime: time,
      payload: 'attendance_$staffId',
    );
  }

  /// Notify salary generated
  Future<void> notifySalaryGenerated(
    int staffId,
    double amount,
    String month,
  ) async {
    await showNotification(
      id: staffId + 5000,
      title: 'Salary Credited',
      body: 'Your salary for $month of $amount has been credited.',
      payload: 'salary_$staffId',
    );
  }

  /// Notify leave request update
  Future<void> notifyLeaveUpdate(int staffId, String status) async {
    await showNotification(
      id: staffId + 6000,
      title: 'Leave Request $status',
      body: 'Your leave request has been $status.',
      payload: 'leave_$staffId',
    );
  }
}
