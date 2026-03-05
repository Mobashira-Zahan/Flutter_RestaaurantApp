// lib/models/order_model.dart

import 'package:restaurant/core/enums/order_status.dart';
import 'package:restaurant/core/enums/payment_status.dart';

class OrderModel {
  int? id;
  int userId;
  String orderNumber;
  double totalAmount;
  double taxAmount;
  double? deliveryCharge;
  double discountAmount;
  double grandTotal;
  String orderStatus; // use OrderStatus enum
  String paymentStatus; // use PaymentStatus enum
  String orderDate;
  String? deliveryDate;
  String? specialInstructions;
  String createdAt;
  String? updatedAt;

  OrderModel({
    this.id,
    required this.userId,
    required this.orderNumber,
    required this.totalAmount,
    required this.taxAmount,
    this.deliveryCharge,
    this.discountAmount = 0.0,
    required this.grandTotal,
    required this.orderStatus,
    required this.paymentStatus,
    required this.orderDate,
    this.deliveryDate,
    this.specialInstructions,
    required this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      userId: map['user_id'],
      orderNumber: map['order_number'],
      totalAmount: map['total_amount'],
      taxAmount: map['tax_amount'],
      deliveryCharge: map['delivery_charge'],
      discountAmount: map['discount_amount'] ?? 0.0,
      grandTotal: map['grand_total'],
      orderStatus: map['order_status'],
      paymentStatus: map['payment_status'],
      orderDate: map['order_date'],
      deliveryDate: map['delivery_date'],
      specialInstructions: map['special_instructions'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'order_number': orderNumber,
      'total_amount': totalAmount,
      'tax_amount': taxAmount,
      'delivery_charge': deliveryCharge,
      'discount_amount': discountAmount,
      'grand_total': grandTotal,
      'order_status': orderStatus,
      'payment_status': paymentStatus,
      'order_date': orderDate,
      'delivery_date': deliveryDate,
      'special_instructions': specialInstructions,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  OrderStatus get orderStatusEnum => OrderStatus.fromString(orderStatus);
  PaymentStatus get paymentStatusEnum => PaymentStatus.fromString(paymentStatus);
}