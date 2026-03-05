// lib/core/design/app_colors.dart

import 'package:flutter/material.dart';

/// Centralized color definitions for the app
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFFD32F2F); // Deep red - restaurant theme
  static const Color primaryLight = Color(0xFFFF6659);
  static const Color primaryDark = Color(0xFF9A0007);

  // Secondary Colors
  static const Color secondary = Color(0xFFFFA000); // Amber - for highlights
  static const Color secondaryLight = Color(0xFFFFD54F);
  static const Color secondaryDark = Color(0xFFC67100);

  // Background Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color scaffoldBackground = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFF000000);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF2196F3);

  // Order Status Colors
  static const Color orderPending = Color(0xFFFFA500); // Orange
  static const Color orderConfirmed = Color(0xFF2196F3); // Blue
  static const Color orderPreparing = Color(0xFFFFC107); // Amber
  static const Color orderReady = Color(0xFF4CAF50); // Green
  static const Color orderCompleted = Color(0xFF4CAF50); // Green
  static const Color orderCancelled = Color(0xFFF44336); // Red
  static const Color orderDelivered = Color(0xFF4CAF50); // Green

  // Table Status Colors
  static const Color tableAvailable = Color(0xFF4CAF50); // Green
  static const Color tableOccupied = Color(0xFFF44336); // Red
  static const Color tableReserved = Color(0xFFFFA500); // Orange

  // Attendance Status Colors
  static const Color attendancePresent = Color(0xFF4CAF50); // Green
  static const Color attendanceAbsent = Color(0xFFF44336); // Red
  static const Color attendanceLate = Color(0xFFFFA500); // Orange
  static const Color attendanceHalfDay = Color(0xFFFFB300); // Amber

  // Inventory Status Colors
  static const Color inventoryInStock = Color(0xFF4CAF50); // Green
  static const Color inventoryLowStock = Color(0xFFFFA500); // Orange
  static const Color inventoryOutOfStock = Color(0xFFF44336); // Red

  // Divider
  static const Color divider = Color(0xFFE0E0E0);

  // Card Shadows
  static const Color shadow = Color(0x1F000000); // with opacity

  // Gradient for special sections
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryLight, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shimmer effect colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Transparent
  static const Color transparent = Colors.transparent;
}
