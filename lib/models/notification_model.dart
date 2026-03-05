// lib/models/notification_model.dart

class NotificationModel {
  int? id;
  int userId;
  String title;
  String body;
  String type; // order, delivery, attendance, etc.
  int isRead; // 0 false, 1 true
  String? data; // JSON string for extra data
  String createdAt;

  NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = 0,
    this.data,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'],
      userId: map['user_id'],
      title: map['title'],
      body: map['body'],
      type: map['type'],
      isRead: map['is_read'] ?? 0,
      data: map['data'],
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'is_read': isRead,
      'data': data,
      'created_at': createdAt,
    };
  }

  bool get read => isRead == 1;
}