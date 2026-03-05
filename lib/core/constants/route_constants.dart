// lib/core/constants/route_constants.dart

/// Route names for navigation
class RouteConstants {
  // Initial route
  static const String splash = '/';

  // Auth
  static const String auth = '/auth';

  // Admin routes
  static const String adminDashboard = '/admin/dashboard';
  static const String adminManageMenu = '/admin/manage-menu';
  static const String adminInventory = '/admin/inventory';
  static const String adminKitchenDisplay = '/admin/kitchen';
  static const String adminReports = '/admin/reports';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminTableManagement = '/admin/tables';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetails = '/admin/order-details';
  static const String adminDeliveryDetails = '/admin/delivery-details';
  static const String adminPaymentDetails = '/admin/payment-details';
  static const String adminStaffManagement = '/admin/staff';
  static const String adminAttendance = '/admin/attendance';
  // New admin routes for leave and salary
  static const String adminLeaveRequests = '/admin/leave-requests';
  static const String adminSalaryGeneration = '/admin/salary-generation';
  static const String adminShiftManagement = '/admin/shifts';

  // User routes
  static const String userDashboard = '/user/dashboard';
  static const String userMenu = '/user/menu';
  static const String userCart = '/user/cart';
  static const String userPayment = '/user/payment';
  static const String userInvoice = '/user/invoice';
  static const String userDelivery = '/user/delivery';
  static const String userTableBooking = '/user/table-booking';
  static const String userOrderHistory = '/user/orders';
  static const String userOrderDetail = '/user/order-detail';
  static const String userProfile = '/user/profile';

  // Staff routes
  static const String staffDashboard = '/staff/dashboard';
  static const String staffProfile = '/staff/profile';
  static const String staffNotifications = '/staff/notifications';
  static const String staffAttendance = '/staff/attendance';
  static const String staffShiftCalendar = '/staff/shift-calendar';
  // New staff routes for leave and salary history
  static const String staffLeaveRequest = '/staff/leave-request';
  static const String staffSalaryHistory = '/staff/salary-history';

  // Helper method to get route name by role and screen
  static String getRouteForRole(String role, String screen) {
    switch (role) {
      case 'admin':
        return _getAdminRoute(screen);
      case 'staff':
        return _getStaffRoute(screen);
      case 'user':
        return _getUserRoute(screen);
      default:
        return auth;
    }
  }

  static String _getAdminRoute(String screen) {
    switch (screen) {
      case 'dashboard':
        return adminDashboard;
      case 'menu':
        return adminManageMenu;
      case 'orders':
        return adminOrders;
      // Add more as needed
      default:
        return adminDashboard;
    }
  }

  static String _getStaffRoute(String screen) {
    switch (screen) {
      case 'dashboard':
        return staffDashboard;
      case 'profile':
        return staffProfile;
      case 'attendance':
        return staffAttendance;
      default:
        return staffDashboard;
    }
  }

  static String _getUserRoute(String screen) {
    switch (screen) {
      case 'dashboard':
        return userDashboard;
      case 'menu':
        return userMenu;
      case 'cart':
        return userCart;
      case 'profile':
        return userProfile;
      default:
        return userDashboard;
    }
  }
}