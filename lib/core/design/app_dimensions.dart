// lib/core/design/app_dimensions.dart

import 'package:flutter/material.dart';

/// Centralized dimensions and spacing constants for the app
class AppDimensions {
  // Private constructor
  AppDimensions._();

  // Padding and Margins
  static const double paddingXXS = 2.0;
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 12.0;
  static const double paddingL = 16.0;
  static const double paddingXL = 20.0;
  static const double paddingXXL = 24.0;
  static const double paddingXXXL = 32.0;

  // Border Radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusCircular = 999.0; // for circular widgets

  // Font Sizes (redundant but kept for consistency)
  static const double fontSizeXS = 10.0;
  static const double fontSizeS = 12.0;
  static const double fontSizeM = 14.0;
  static const double fontSizeL = 16.0;
  static const double fontSizeXL = 18.0;
  static const double fontSizeXXL = 20.0;
  static const double fontSizeXXXL = 24.0;
  static const double fontSizeDisplay = 32.0;

  // Icon Sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 28.0;
  static const double iconXL = 32.0;
  static const double iconXXL = 40.0;

  // Button Sizes
  static const double buttonHeightS = 32.0;
  static const double buttonHeightM = 40.0;
  static const double buttonHeightL = 48.0;
  static const double buttonHeightXL = 56.0;

  static const double buttonWidthMin = 64.0;
  static const double buttonWidthMax = double.infinity;

  // Input Field Sizes
  static const double inputHeightS = 40.0;
  static const double inputHeightM = 48.0;
  static const double inputHeightL = 56.0;

  // Image Sizes
  static const double imageThumbnail = 50.0;
  static const double imageSmall = 80.0;
  static const double imageMedium = 120.0;
  static const double imageLarge = 200.0;
  static const double imageCoverHeight = 200.0;

  // Card Dimensions
  static const double cardElevation = 2.0;
  static const double cardElevationPressed = 4.0;
  static const double cardRadius = radiusM;
  static const double cardMargin = paddingS;
  static const double cardPadding = paddingM;

  // AppBar
  static const double appBarHeight = 56.0;
  static const double appBarElevation = 4.0;

  // Bottom Navigation Bar
  static const double bottomNavBarHeight = 60.0;

  // Drawer
  static const double drawerWidth = 280.0;

  // Dialog
  static const double dialogElevation = 8.0;
  static const double dialogRadius = radiusM;

  // Grid spacing
  static const double gridSpacing = paddingM;
  static const double gridRunSpacing = paddingM;

  // Dividers
  static const double dividerThickness = 1.0;

  // Progress indicators
  static const double progressSize = 40.0;

  // Shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4)),
  ];

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Screen size breakpoints (responsive design)
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;

  // Maximum content width for large screens
  static const double maxContentWidth = 1200.0;

  // Helper methods for responsive sizing
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < mobileBreakpoint) {
      return baseSize;
    } else if (screenWidth < tabletBreakpoint) {
      return baseSize * 1.1;
    } else if (screenWidth < desktopBreakpoint) {
      return baseSize * 1.2;
    } else {
      return baseSize * 1.3;
    }
  }

  static double getResponsivePadding(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < mobileBreakpoint) {
      return paddingM;
    } else if (screenWidth < tabletBreakpoint) {
      return paddingL;
    } else if (screenWidth < desktopBreakpoint) {
      return paddingXL;
    } else {
      return paddingXXL;
    }
  }
}
