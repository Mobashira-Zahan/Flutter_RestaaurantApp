// lib/core/utils/validators.dart

import 'package:restaurant/core/constants/app_constants.dart';

/// Utility class for input validation
class Validators {
  // Private constructor
  Validators._();

  // -------------------- Email Validation --------------------

  /// Validates email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    // Regular expression for email validation
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // -------------------- Password Validation --------------------

  /// Validates password (min length, etc.)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }

    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password must not exceed ${AppConstants.maxPasswordLength} characters';
    }

    // Optional: check for at least one uppercase, one lowercase, one digit
    // Uncomment if needed
    /*
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one digit';
    }
    */

    return null;
  }

  /// Validates confirm password
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  // -------------------- Phone Number Validation --------------------

  /// Validates phone number (Bangladeshi format)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters
    String digits = value.replaceAll(RegExp(r'\D'), '');

    // Check length (11 digits for BD numbers starting with 01)
    if (digits.length != 11) {
      return 'Phone number must be 11 digits';
    }

    // Check if starts with 01
    if (!digits.startsWith('01')) {
      return 'Phone number must start with 01';
    }

    // Check if all are digits (already removed non-digits)
    return null;
  }

  // -------------------- Name Validation --------------------

  /// Validates name (not empty, min length)
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (value.length > 50) {
      return 'Name must not exceed 50 characters';
    }

    return null;
  }

  // -------------------- Empty Field Validation --------------------

  /// Generic required field validation
  static String? validateRequired(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // -------------------- Number Validation --------------------

  /// Validate that input is a positive number
  static String? validatePositiveNumber(
    String? value, {
    String fieldName = 'Value',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number <= 0) {
      return '$fieldName must be greater than zero';
    }

    return null;
  }

  /// Validate that input is an integer
  static String? validateInteger(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Enter a valid whole number';
    }

    return null;
  }

  // -------------------- Address Validation --------------------

  /// Simple address validation
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required';
    }

    if (value.length < 5) {
      return 'Please enter a complete address';
    }

    return null;
  }

  // -------------------- Table/Person Capacity --------------------

  /// Validate guest count for table booking
  static String? validateGuestCount(String? value, int maxCapacity) {
    if (value == null || value.isEmpty) {
      return 'Number of guests is required';
    }

    final count = int.tryParse(value);
    if (count == null || count <= 0) {
      return 'Enter a valid number';
    }

    if (count > maxCapacity) {
      return 'Maximum capacity is $maxCapacity guests';
    }

    return null;
  }

  // -------------------- Percentage Validation --------------------

  /// Validate percentage (0-100)
  static String? validatePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Percentage is required';
    }

    final percent = double.tryParse(value);
    if (percent == null) {
      return 'Enter a valid percentage';
    }

    if (percent < 0 || percent > 100) {
      return 'Percentage must be between 0 and 100';
    }

    return null;
  }
}
