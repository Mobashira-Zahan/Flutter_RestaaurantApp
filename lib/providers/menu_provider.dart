// lib/providers/menu_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/menu_repo.dart';
import 'package:restaurant/models/category_model.dart';
import 'package:restaurant/models/menu_item_model.dart';

class MenuProvider extends ChangeNotifier {
  final MenuRepo _menuRepo = MenuRepo();

  List<CategoryModel> _categories = [];
  List<MenuItemModel> _menuItems = [];
  bool _isLoading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  List<MenuItemModel> get menuItems => _menuItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Categories
  Future<void> loadCategories() async {
    _setLoading(true);
    try {
      _categories = await _menuRepo.getAllCategories();
    } catch (e) {
      _error = 'Failed to load categories: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    _setLoading(true);
    try {
      final id = await _menuRepo.insertCategory(category);
      if (id > 0) {
        category.id = id;
        _categories.add(category);
      }
    } catch (e) {
      _error = 'Failed to add category: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    _setLoading(true);
    try {
      await _menuRepo.updateCategory(category);
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) _categories[index] = category;
    } catch (e) {
      _error = 'Failed to update category: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCategory(int id) async {
    _setLoading(true);
    try {
      await _menuRepo.deleteCategory(id);
      _categories.removeWhere((c) => c.id == id);
    } catch (e) {
      _error = 'Failed to delete category: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Menu Items
  Future<void> loadMenuItems({int? categoryId}) async {
    _setLoading(true);
    try {
      if (categoryId != null) {
        _menuItems = await _menuRepo.getMenuItemsByCategory(categoryId);
      } else {
        _menuItems = await _menuRepo.getAllMenuItems();
      }
    } catch (e) {
      _error = 'Failed to load menu items: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addMenuItem(MenuItemModel item) async {
    _setLoading(true);
    try {
      final id = await _menuRepo.insertMenuItem(item);
      if (id > 0) {
        item.id = id;
        _menuItems.add(item);
      }
    } catch (e) {
      _error = 'Failed to add menu item: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateMenuItem(MenuItemModel item) async {
    _setLoading(true);
    try {
      await _menuRepo.updateMenuItem(item);
      final index = _menuItems.indexWhere((i) => i.id == item.id);
      if (index != -1) _menuItems[index] = item;
    } catch (e) {
      _error = 'Failed to update menu item: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteMenuItem(int id) async {
    _setLoading(true);
    try {
      await _menuRepo.deleteMenuItem(id);
      _menuItems.removeWhere((i) => i.id == id);
    } catch (e) {
      _error = 'Failed to delete menu item: $e';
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

  Future<void> updateStock(int menuItemId, int newQuantity) async {
  _setLoading(true);
  try {
    await _menuRepo.updateStock(menuItemId, newQuantity);
    // লোকাল লিস্ট আপডেট করুন
    final index = _menuItems.indexWhere((item) => item.id == menuItemId);
    if (index != -1) {
      _menuItems[index].stockQuantity = newQuantity;
      _menuItems[index].updatedAt = DateTime.now().toIso8601String();
    }
  } catch (e) {
    _error = 'Failed to update stock: $e';
  } finally {
    _setLoading(false);
  }
}
}