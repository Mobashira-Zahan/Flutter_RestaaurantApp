// lib/core/enums/inventory_status.dart

enum InventoryStatus {
  inStock,
  lowStock,
  outOfStock;

  String get displayName {
    switch (this) {
      case InventoryStatus.inStock:
        return 'In Stock';
      case InventoryStatus.lowStock:
        return 'Low Stock';
      case InventoryStatus.outOfStock:
        return 'Out of Stock';
    }
  }

  static InventoryStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'in_stock':
      case 'in stock':
        return InventoryStatus.inStock;
      case 'low_stock':
      case 'low stock':
        return InventoryStatus.lowStock;
      case 'out_of_stock':
      case 'out of stock':
        return InventoryStatus.outOfStock;
      default:
        return InventoryStatus.inStock;
    }
  }

  String toJson() => name;
}
