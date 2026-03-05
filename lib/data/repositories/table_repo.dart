// lib/data/repositories/table_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/table_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/table_status.dart';

class TableRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createTable(TableModel table) async {
    return await _dbHelper.insert(TableNames.tables, table.toMap());
  }

  Future<List<TableModel>> getAllTables() async {
    final maps = await _dbHelper.queryAll(TableNames.tables);
    return maps.map((map) => TableModel.fromMap(map)).toList();
  }

  Future<TableModel?> getTableById(int id) async {
    final maps = await _dbHelper.query(
      TableNames.tables,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return TableModel.fromMap(maps.first);
    return null;
  }

  Future<int> updateTable(TableModel table) async {
    return await _dbHelper.update(
      TableNames.tables,
      table.toMap(),
      'id = ?',
      [table.id],
    );
  }

  Future<int> updateTableStatus(int tableId, TableStatus status) async {
    return await _dbHelper.update(
      TableNames.tables,
      {'status': status.name},
      'id = ?',
      [tableId],
    );
  }

  Future<int> deleteTable(int id) async {
    return await _dbHelper.delete(
      TableNames.tables,
      'id = ?',
      [id],
    );
  }
}