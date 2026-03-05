// lib/data/repositories/invoice_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/invoice_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class InvoiceRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createInvoice(InvoiceModel invoice) async {
    return await _dbHelper.insert(TableNames.invoices, invoice.toMap());
  }

  Future<InvoiceModel?> getInvoiceByOrder(int orderId) async {
    final maps = await _dbHelper.query(
      TableNames.invoices,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    if (maps.isNotEmpty) return InvoiceModel.fromMap(maps.first);
    return null;
  }

  Future<List<InvoiceModel>> getAllInvoices() async {
    final maps = await _dbHelper.queryAll(TableNames.invoices);
    return maps.map((map) => InvoiceModel.fromMap(map)).toList();
  }

  Future<int> updateInvoicePdfPath(int invoiceId, String pdfPath) async {
    return await _dbHelper.update(
      TableNames.invoices,
      {'pdf_path': pdfPath},
      'id = ?',
      [invoiceId],
    );
  }
}
