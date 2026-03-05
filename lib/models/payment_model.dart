// lib/models/payment_model.dart

import 'package:restaurant/core/enums/payment_status.dart';

class PaymentModel {
  int? id;
  int orderId;
  double amount;
  String paymentMethod; // cash, card, mobile banking etc.
  String paymentStatus; // use PaymentStatus enum
  String? transactionId;
  String paymentDate;
  String createdAt;
  String? updatedAt;

  PaymentModel({
    this.id,
    required this.orderId,
    required this.amount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.transactionId,
    required this.paymentDate,
    required this.createdAt,
    this.updatedAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      orderId: map['order_id'],
      amount: map['amount'],
      paymentMethod: map['payment_method'],
      paymentStatus: map['payment_status'],
      transactionId: map['transaction_id'],
      paymentDate: map['payment_date'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'amount': amount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'transaction_id': transactionId,
      'payment_date': paymentDate,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  PaymentStatus get paymentStatusEnum => PaymentStatus.fromString(paymentStatus);
}