// lib/models/user_model.dart

import 'package:restaurant/core/enums/user_role.dart';

class UserModel {
  int? id;
  String name;
  String email;
  String password;
  String role; // 'admin', 'user', 'staff' (use UserRole enum)
  String? phone;
  String? address;
  String? imagePath;
  String createdAt;
  String? updatedAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.address,
    this.imagePath,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
      phone: map['phone'],
      address: map['address'],
      imagePath: map['image_path'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'address': address,
      'image_path': imagePath,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  UserRole get roleEnum => UserRole.fromString(role);
}