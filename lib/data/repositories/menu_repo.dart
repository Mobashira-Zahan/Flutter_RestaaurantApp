// lib/data/repositories/menu_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/category_model.dart';
import 'package:restaurant/models/menu_item_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class MenuRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ---------- Categories ----------
  Future<int> insertCategory(CategoryModel category) async {
    return await _dbHelper.insert(TableNames.categories, category.toMap());
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final maps = await _dbHelper.queryAll(TableNames.categories);
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<CategoryModel?> getCategoryById(int id) async {
    final maps = await _dbHelper.query(
      TableNames.categories,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return CategoryModel.fromMap(maps.first);
    return null;
  }

  Future<int> updateCategory(CategoryModel category) async {
    return await _dbHelper.update(
      TableNames.categories,
      category.toMap(),
      'id = ?',
      [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    return await _dbHelper.delete(
      TableNames.categories,
      'id = ?',
      [id],
    );
  }

  // ---------- Menu Items ----------
  Future<int> insertMenuItem(MenuItemModel item) async {
    return await _dbHelper.insert(TableNames.menuItems, item.toMap());
  }

  Future<List<MenuItemModel>> getAllMenuItems() async {
    final maps = await _dbHelper.queryAll(TableNames.menuItems);
    return maps.map((map) => MenuItemModel.fromMap(map)).toList();
  }

  Future<List<MenuItemModel>> getMenuItemsByCategory(int categoryId) async {
    final maps = await _dbHelper.query(
      TableNames.menuItems,
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    return maps.map((map) => MenuItemModel.fromMap(map)).toList();
  }

  Future<MenuItemModel?> getMenuItemById(int id) async {
    final maps = await _dbHelper.query(
      TableNames.menuItems,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return MenuItemModel.fromMap(maps.first);
    return null;
  }

  Future<int> updateMenuItem(MenuItemModel item) async {
    return await _dbHelper.update(
      TableNames.menuItems,
      item.toMap(),
      'id = ?',
      [item.id],
    );
  }

  Future<int> deleteMenuItem(int id) async {
    return await _dbHelper.delete(
      TableNames.menuItems,
      'id = ?',
      [id],
    );
  }

  Future<int> updateStock(int menuItemId, int newQuantity) async {
  return await _dbHelper.update(
    TableNames.menuItems,
    {'stock_quantity': newQuantity, 'updated_at': DateTime.now().toIso8601String()},
    'id = ?',
    [menuItemId],
  );
}
}