// lib/providers/table_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/table_repo.dart';
import 'package:restaurant/models/table_model.dart';
import 'package:restaurant/core/enums/table_status.dart';

class TableProvider extends ChangeNotifier {
  final TableRepo _tableRepo = TableRepo();

  List<TableModel> _tables = [];
  bool _isLoading = false;
  String? _error;

  List<TableModel> get tables => _tables;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTables() async {
    _setLoading(true);
    try {
      _tables = await _tableRepo.getAllTables();
    } catch (e) {
      _error = 'Failed to load tables: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTable(TableModel table) async {
    _setLoading(true);
    try {
      final id = await _tableRepo.createTable(table);
      if (id > 0) {
        table.id = id;
        _tables.add(table);
      }
    } catch (e) {
      _error = 'Failed to add table: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTable(TableModel table) async {
    _setLoading(true);
    try {
      await _tableRepo.updateTable(table);
      final index = _tables.indexWhere((t) => t.id == table.id);
      if (index != -1) _tables[index] = table;
    } catch (e) {
      _error = 'Failed to update table: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTableStatus(int tableId, TableStatus status) async {
    _setLoading(true);
    try {
      await _tableRepo.updateTableStatus(tableId, status);
      final index = _tables.indexWhere((t) => t.id == tableId);
      if (index != -1) {
        _tables[index].status = status.name;
      }
    } catch (e) {
      _error = 'Failed to update table status: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTable(int id) async {
    _setLoading(true);
    try {
      await _tableRepo.deleteTable(id);
      _tables.removeWhere((t) => t.id == id);
    } catch (e) {
      _error = 'Failed to delete table: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}