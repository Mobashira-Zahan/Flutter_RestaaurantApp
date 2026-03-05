// lib/models/delivery_model.dart

import 'package:restaurant/core/enums/delivery_status.dart';

class DeliveryModel {
  int? id;
  int orderId;
  String deliveryAddress;
  String contactPhone;
  String contactName;
  String? deliveryInstructions;
  String deliveryStatus; // use DeliveryStatus enum
  int? assignedStaffId;
  String? estimatedDeliveryTime;
  String? actualDeliveryTime;
  String createdAt;
  String? updatedAt;

  DeliveryModel({
    this.id,
    required this.orderId,
    required this.deliveryAddress,
    required this.contactPhone,
    required this.contactName,
    this.deliveryInstructions,
    required this.deliveryStatus,
    this.assignedStaffId,
    this.estimatedDeliveryTime,
    this.actualDeliveryTime,
    required this.createdAt,
    this.updatedAt,
  });

  factory DeliveryModel.fromMap(Map<String, dynamic> map) {
    return DeliveryModel(
      id: map['id'],
      orderId: map['order_id'],
      deliveryAddress: map['delivery_address'],
      contactPhone: map['contact_phone'],
      contactName: map['contact_name'],
      deliveryInstructions: map['delivery_instructions'],
      deliveryStatus: map['delivery_status'],
      assignedStaffId: map['assigned_staff_id'],
      estimatedDeliveryTime: map['estimated_delivery_time'],
      actualDeliveryTime: map['actual_delivery_time'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'delivery_address': deliveryAddress,
      'contact_phone': contactPhone,
      'contact_name': contactName,
      'delivery_instructions': deliveryInstructions,
      'delivery_status': deliveryStatus,
      'assigned_staff_id': assignedStaffId,
      'estimated_delivery_time': estimatedDeliveryTime,
      'actual_delivery_time': actualDeliveryTime,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  DeliveryStatus get deliveryStatusEnum => DeliveryStatus.fromString(deliveryStatus);
}