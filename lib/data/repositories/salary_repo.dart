import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/salary_payment_model.dart';

class SalaryRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createPayment(SalaryPaymentModel payment) async {
    return await _dbHelper.insert('salary_payments', payment.toMap());
  }

  Future<List<SalaryPaymentModel>> getPaymentsByStaff(int staffId) async {
    final maps = await _dbHelper.query(
      'salary_payments',
      where: 'staff_id = ?',
      whereArgs: [staffId],
      orderBy: 'payment_date DESC',
    );
    return maps.map((map) => SalaryPaymentModel.fromMap(map)).toList();
  }

  Future<List<SalaryPaymentModel>> getAllPayments() async {
    final maps = await _dbHelper.queryAll('salary_payments');
    return maps.map((map) => SalaryPaymentModel.fromMap(map)).toList();
  }

  Future<double> getTotalSalaryForMonth(String month) async {
    final result = await _dbHelper.rawQuery(
      'SELECT SUM(amount) as total FROM salary_payments WHERE month = ?',
      [month],
    );
    return result.first['total'] as double? ?? 0.0;
  }

  Future<int> updatePayment(SalaryPaymentModel payment) async {
    return await _dbHelper.update(
      'salary_payments',
      payment.toMap(),
      'id = ?',
      [payment.id],
    );
  }

  Future<int> deletePayment(int id) async {
    return await _dbHelper.delete('salary_payments', 'id = ?', [id]);
  }
}
