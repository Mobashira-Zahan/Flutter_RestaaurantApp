// lib/core/enums/user_role.dart

enum UserRole {
  admin,
  user,
  staff;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.user:
        return 'User';
      case UserRole.staff:
        return 'Staff';
    }
  }

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
        return UserRole.user;
      case 'staff':
        return UserRole.staff;
      default:
        return UserRole.user; // default fallback
    }
  }

  String toJson() => name;
}
