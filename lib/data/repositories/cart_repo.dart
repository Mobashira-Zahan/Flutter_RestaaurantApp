// lib/data/repositories/cart_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/cart_item_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class CartRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Add item to cart (if exists, increase quantity)
  Future<int> addToCart(CartItemModel item) async {
    // Check if same item already in cart for this user
    final existing = await _dbHelper.query(
      TableNames.cartItems,
      where: 'user_id = ? AND menu_item_id = ?',
      whereArgs: [item.userId, item.menuItemId],
    );
    if (existing.isNotEmpty) {
      // Update quantity
      final existingItem = CartItemModel.fromMap(existing.first);
      existingItem.quantity += item.quantity;
      existingItem.specialInstructions = item.specialInstructions; // merge as needed
      return await _dbHelper.update(
        TableNames.cartItems,
        existingItem.toMap(),
        'id = ?',
        [existingItem.id],
      );
    } else {
      // Insert new
      return await _dbHelper.insert(TableNames.cartItems, item.toMap());
    }
  }

  // Get all cart items for a user
  Future<List<CartItemModel>> getCartItems(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.cartItems,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'added_at DESC',
    );
    return maps.map((map) => CartItemModel.fromMap(map)).toList();
  }

  // Update cart item quantity
  Future<int> updateCartItem(CartItemModel item) async {
    return await _dbHelper.update(
      TableNames.cartItems,
      item.toMap(),
      'id = ?',
      [item.id],
    );
  }

  // Remove single item from cart
  Future<int> removeFromCart(int cartItemId) async {
    return await _dbHelper.delete(
      TableNames.cartItems,
      'id = ?',
      [cartItemId],
    );
  }

  // Clear entire cart for a user
  Future<int> clearCart(int userId) async {
    return await _dbHelper.delete(
      TableNames.cartItems,
      'user_id = ?',
      [userId],
    );
  }
}