// lib/core/constants/app_constants.dart

/// App-wide constants used throughout the application
class AppConstants {
  // App info
  static const String appName = 'Restaurant Management System';
  static const String appVersion = '1.0.0';
  static const String companyName = 'Your Restaurant Name';

  // Date and time formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'dd/MM/yyyy hh:mm a';
  static const String serverDateFormat = 'yyyy-MM-dd';
  static const String serverDateTimeFormat = 'yyyy-MM-dd HH:mm:ss';

  // Currency
  static const String currencySymbol = '৳';
  static const String currencyCode = 'BDT';
  static const int currencyDecimalDigits = 2;

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const int minPhoneLength = 11;
  static const int maxPhoneLength = 14;

  // Database
  static const String databaseName = 'restaurant.db';
  static const int databaseVersion = 4;

  // SharedPreferences keys
  static const String prefUserId = 'userId';
  static const String prefUserRole = 'userRole';
  static const String prefIsLoggedIn = 'isLoggedIn';
  static const String prefThemeMode = 'themeMode';
  static const String prefLanguage = 'language';
  static const String prefFirstLaunch = 'firstLaunch';

  // Default images
  static const String defaultFoodImage = 'assets/images/default_food.png';
  static const String defaultUserImage = 'assets/images/default_user.png';
  static const String defaultRestaurantImage = 'assets/images/restaurant.png';

  // Timeouts (in milliseconds)
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Delivery
  static const double defaultDeliveryCharge = 50.0;
  static const double freeDeliveryMinimum = 500.0;

  // Tax
  static const double taxPercentage = 5.0; // 5% VAT

  // Order status colors (can be used in UI)
  static const Map<String, int> orderStatusColors = {
    'pending': 0xFFFFA500, // Orange
    'confirmed': 0xFF2196F3, // Blue
    'preparing': 0xFFFFC107, // Amber
    'ready': 0xFF4CAF50, // Green
    'completed': 0xFF4CAF50, // Green
    'cancelled': 0xFFF44336, // Red
    'delivered': 0xFF4CAF50, // Green
  };
}
