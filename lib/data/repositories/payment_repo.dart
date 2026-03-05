// lib/data/repositories/payment_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/payment_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/payment_status.dart';

class PaymentRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createPayment(PaymentModel payment) async {
    return await _dbHelper.insert(TableNames.payments, payment.toMap());
  }

  Future<PaymentModel?> getPaymentByOrder(int orderId) async {
    final maps = await _dbHelper.query(
      TableNames.payments,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    if (maps.isNotEmpty) return PaymentModel.fromMap(maps.first);
    return null;
  }

  Future<int> updatePaymentStatus(int paymentId, PaymentStatus status) async {
    return await _dbHelper.update(
      TableNames.payments,
      {'payment_status': status.name},
      'id = ?',
      [paymentId],
    );
  }

  // For reports
  Future<List<PaymentModel>> getAllPayments() async {
    final maps = await _dbHelper.queryAll(TableNames.payments);
    return maps.map((map) => PaymentModel.fromMap(map)).toList();
  }
}