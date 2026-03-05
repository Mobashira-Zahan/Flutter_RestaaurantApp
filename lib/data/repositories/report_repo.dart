// lib/data/repositories/report_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/menu_item_model.dart';

class ReportRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get sales summary for a date range
  Future<Map<String, dynamic>> getSalesSummary(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_orders,
        SUM(grand_total) as total_revenue,
        AVG(grand_total) as avg_order_value,
        SUM(CASE WHEN order_status = 'completed' THEN 1 ELSE 0 END) as completed_orders,
        SUM(CASE WHEN payment_status = 'paid' THEN grand_total ELSE 0 END) as paid_revenue
      FROM ${TableNames.orders}
      WHERE order_date BETWEEN ? AND ?
    ''', [start.toIso8601String(), end.toIso8601String()]);

    if (result.isNotEmpty) {
      return result.first;
    }
    return {};
  }

  // Get popular items (top selling)
  Future<List<Map<String, dynamic>>> getPopularItems({int limit = 10}) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        mi.id,
        mi.name,
        mi.price,
        SUM(oi.quantity) as total_quantity,
        SUM(oi.total_price) as total_sales
      FROM ${TableNames.orderItems} oi
      INNER JOIN ${TableNames.menuItems} mi ON oi.menu_item_id = mi.id
      GROUP BY mi.id
      ORDER BY total_quantity DESC
      LIMIT ?
    ''', [limit]);
    return result;
  }

  // Get orders by status (for pie chart)
  Future<Map<String, int>> getOrdersByStatus() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT order_status, COUNT(*) as count
      FROM ${TableNames.orders}
      GROUP BY order_status
    ''');
    Map<String, int> map = {};
    for (var row in result) {
      map[row['order_status'] as String] = row['count'] as int;
    }
    return map;
  }

  // Get daily sales for a month
  Future<List<Map<String, dynamic>>> getDailySales(int year, int month) async {
    final db = await _dbHelper.database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 0).toIso8601String();
    final result = await db.rawQuery('''
      SELECT 
        DATE(order_date) as date,
        COUNT(*) as orders,
        SUM(grand_total) as revenue
      FROM ${TableNames.orders}
      WHERE order_date BETWEEN ? AND ?
      GROUP BY DATE(order_date)
      ORDER BY date
    ''', [start, end]);
    return result;
  }

  // Staff attendance report for a month
  Future<List<Map<String, dynamic>>> getStaffAttendanceReport(int year, int month) async {
    final db = await _dbHelper.database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 0).toIso8601String();
    final result = await db.rawQuery('''
      SELECT 
        u.name,
        a.status,
        COUNT(*) as days
      FROM ${TableNames.attendance} a
      INNER JOIN ${TableNames.staff} s ON a.staff_id = s.id
      INNER JOIN ${TableNames.users} u ON s.user_id = u.id
      WHERE a.date BETWEEN ? AND ?
      GROUP BY u.name, a.status
      ORDER BY u.name, a.status
    ''', [start, end]);
    return result;
  }
}