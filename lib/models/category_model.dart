// lib/models/category_model.dart

class CategoryModel {
  int? id;
  String name;
  String? description;
  String? imagePath;
  String createdAt;
  String? updatedAt;

  CategoryModel({
    this.id,
    required this.name,
    this.description,
    this.imagePath,
    required this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      imagePath: map['image_path'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_path': imagePath,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}