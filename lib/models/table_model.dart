// lib/models/table_model.dart

import 'package:restaurant/core/enums/table_status.dart';

class TableModel {
  int? id;
  String tableNumber;
  int capacity;
  String status; // use TableStatus enum
  String? location;
  String createdAt;
  String? updatedAt;

  TableModel({
    this.id,
    required this.tableNumber,
    required this.capacity,
    required this.status,
    this.location,
    required this.createdAt,
    this.updatedAt,
  });

  factory TableModel.fromMap(Map<String, dynamic> map) {
    return TableModel(
      id: map['id'],
      tableNumber: map['table_number'],
      capacity: map['capacity'],
      status: map['status'],
      location: map['location'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'table_number': tableNumber,
      'capacity': capacity,
      'status': status,
      'location': location,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  TableStatus get statusEnum => TableStatus.fromString(status);
}