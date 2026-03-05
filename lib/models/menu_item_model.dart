// lib/models/menu_item_model.dart

class MenuItemModel {
  int? id;
  int categoryId;
  String name;
  String? description;
  double price;
  String? imagePath;
  int isAvailable; // 1 for true, 0 for false
  int stockQuantity; // new field
  String createdAt;
  String? updatedAt;

  MenuItemModel({
    this.id,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imagePath,
    required this.isAvailable,
    required this.stockQuantity, // add this
    required this.createdAt,
    this.updatedAt,
  });

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    return MenuItemModel(
      id: map['id'],
      categoryId: map['category_id'],
      name: map['name'],
      description: map['description'],
      price: map['price'],
      imagePath: map['image_path'],
      isAvailable: map['is_available'],
      stockQuantity: map['stock_quantity'] ?? 0, // add this
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'image_path': imagePath,
      'is_available': isAvailable,
      'stock_quantity': stockQuantity, // add this
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  bool get available => isAvailable == 1;
}