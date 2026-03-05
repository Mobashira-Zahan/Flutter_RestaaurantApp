// lib/models/order_item_model.dart

// Note: This was not listed separately but used in order_repo.
// We'll include it for completeness, placed in models/order_item_model.dart
class OrderItemModel {
  int? id;
  int orderId;
  int menuItemId;
  int quantity;
  double pricePerUnit;
  double totalPrice;
  String? specialInstructions;

  OrderItemModel({
    this.id,
    required this.orderId,
    required this.menuItemId,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalPrice,
    this.specialInstructions,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'],
      orderId: map['order_id'],
      menuItemId: map['menu_item_id'],
      quantity: map['quantity'],
      pricePerUnit: map['price_per_unit'],
      totalPrice: map['total_price'],
      specialInstructions: map['special_instructions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'price_per_unit': pricePerUnit,
      'total_price': totalPrice,
      'special_instructions': specialInstructions,
    };
  }
}