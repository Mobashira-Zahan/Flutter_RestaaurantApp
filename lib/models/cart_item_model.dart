// lib/models/cart_item_model.dart

class CartItemModel {
  int? id;
  int userId;
  int menuItemId;
  int quantity;
  String? specialInstructions;
  String addedAt;

  CartItemModel({
    this.id,
    required this.userId,
    required this.menuItemId,
    required this.quantity,
    this.specialInstructions,
    required this.addedAt,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'],
      userId: map['user_id'],
      menuItemId: map['menu_item_id'],
      quantity: map['quantity'],
      specialInstructions: map['special_instructions'],
      addedAt: map['added_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'special_instructions': specialInstructions,
      'added_at': addedAt,
    };
  }
}