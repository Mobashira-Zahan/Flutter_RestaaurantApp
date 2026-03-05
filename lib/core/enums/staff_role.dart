// lib/core/enums/staff_role.dart

enum StaffRole {
  manager,
  waiter,
  chef,
  delivery;

  String get displayName {
    switch (this) {
      case StaffRole.manager:
        return 'Manager';
      case StaffRole.waiter:
        return 'Waiter';
      case StaffRole.chef:
        return 'Chef';
      case StaffRole.delivery:
        return 'Delivery Boy';
    }
  }

  static StaffRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'manager':
        return StaffRole.manager;
      case 'waiter':
        return StaffRole.waiter;
      case 'chef':
        return StaffRole.chef;
      case 'delivery':
      case 'delivery boy':
        return StaffRole.delivery;
      default:
        return StaffRole.waiter;
    }
  }

  String toJson() => name;
}
