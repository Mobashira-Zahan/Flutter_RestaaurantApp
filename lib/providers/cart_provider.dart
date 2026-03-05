// lib/providers/cart_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/cart_repo.dart';
import 'package:restaurant/data/repositories/menu_repo.dart';
import 'package:restaurant/models/cart_item_model.dart';
import 'package:restaurant/models/menu_item_model.dart';

class CartProvider extends ChangeNotifier {
  final CartRepo _cartRepo = CartRepo();
  final MenuRepo _menuRepo = MenuRepo();

  List<CartItemModel> _cartItems = [];
  List<MenuItemModel> _menuItemDetails = []; // to display name, price etc.
  bool _isLoading = false;
  String? _error;
  int? _currentUserId;

  List<CartItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal {
    double total = 0;
    for (var cartItem in _cartItems) {
      final menuItem = _menuItemDetails.firstWhere(
        (item) => item.id == cartItem.menuItemId,
        orElse: () => MenuItemModel(
          id: 0,
          categoryId: 0,
          name: '',
          price: 0,
          isAvailable: 0,
          stockQuantity: 0,
          createdAt: '',
        ),
      );
      total += menuItem.price * cartItem.quantity;
    }
    return total;
  }

  void setUserId(int userId) {
    _currentUserId = userId;
  }

  Future<void> loadCart() async {
    if (_currentUserId == null) return;
    _setLoading(true);
    try {
      _cartItems = await _cartRepo.getCartItems(_currentUserId!);
      await _loadMenuItemDetails();
    } catch (e) {
      _error = 'Failed to load cart: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadMenuItemDetails() async {
    final allItems = await _menuRepo.getAllMenuItems();
    _menuItemDetails = allItems;
  }

  Future<void> addToCart(CartItemModel item) async {
    if (_currentUserId == null) return;
    _setLoading(true);
    try {
      item.userId = _currentUserId!;
      await _cartRepo.addToCart(item);
      await loadCart(); // reload
    } catch (e) {
      _error = 'Failed to add to cart: $e';
      _setLoading(false);
    }
  }

  Future<void> updateCartItem(CartItemModel item) async {
    _setLoading(true);
    try {
      await _cartRepo.updateCartItem(item);
      await loadCart();
    } catch (e) {
      _error = 'Failed to update cart item: $e';
      _setLoading(false);
    }
  }

  Future<void> removeFromCart(int cartItemId) async {
    _setLoading(true);
    try {
      await _cartRepo.removeFromCart(cartItemId);
      await loadCart();
    } catch (e) {
      _error = 'Failed to remove from cart: $e';
      _setLoading(false);
    }
  }

  Future<void> clearCart() async {
    if (_currentUserId == null) return;
    _setLoading(true);
    try {
      await _cartRepo.clearCart(_currentUserId!);
      _cartItems.clear();
    } catch (e) {
      _error = 'Failed to clear cart: $e';
    } finally {
      _setLoading(false);
    }
  }

  MenuItemModel? getMenuItemForCartItem(CartItemModel cartItem) {
    try {
      return _menuItemDetails.firstWhere(
        (item) => item.id == cartItem.menuItemId,
      );
    } catch (e) {
      return null;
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
