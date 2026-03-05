// lib/core/utils/formatters.dart

import 'dart:math';
import 'package:intl/intl.dart';
import 'package:restaurant/core/constants/app_constants.dart';

/// Utility class for all formatting operations
class Formatters {
  // Private constructor
  Formatters._();

  // -------------------- Date & Time Formatters --------------------

  /// Format date as dd/MM/yyyy
  static String formatDate(DateTime date) {
    return DateFormat(AppConstants.dateFormat).format(date);
  }

  /// Format date as yyyy-MM-dd (for database)
  static String formatDateForDb(DateTime date) {
    return DateFormat(AppConstants.serverDateFormat).format(date);
  }

  /// Format time as hh:mm a
  static String formatTime(DateTime date) {
    return DateFormat(AppConstants.timeFormat).format(date);
  }

  /// Format date and time as dd/MM/yyyy hh:mm a
  static String formatDateTime(DateTime date) {
    return DateFormat(AppConstants.dateTimeFormat).format(date);
  }

  /// Format date as relative (e.g., Today, Yesterday, or actual date)
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    if (date.year == today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return 'Today';
    } else if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    } else {
      return formatDate(date);
    }
  }

  /// Format time ago (e.g., 5 minutes ago)
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDate(date);
    }
  }

  // -------------------- Currency Formatters --------------------

  /// Format amount as currency (e.g., ৳ 1,250.00)
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      symbol: AppConstants.currencySymbol,
      decimalDigits: AppConstants.currencyDecimalDigits,
    );
    return formatter.format(amount);
  }

  /// Format amount without symbol, only with comma separators
  static String formatNumber(double amount) {
    final formatter = NumberFormat(
      '#,###.${'#' * AppConstants.currencyDecimalDigits}',
    );
    return formatter.format(amount);
  }

  /// Format amount with compact notation (e.g., 1.2K)
  static String formatCompactCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  // -------------------- Phone Number Formatters --------------------

  /// Format phone number as +880 1XXX NNN NNN
  static String formatPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digits = phone.replaceAll(RegExp(r'\D'), '');

    // If it's a Bangladeshi number (11 digits starting with 01)
    if (digits.length == 11 && digits.startsWith('01')) {
      return '+880 ${digits.substring(1, 4)} ${digits.substring(4, 7)} ${digits.substring(7)}';
    }
    // If it's 13 digits starting with 8801
    else if (digits.length == 13 && digits.startsWith('8801')) {
      return '+${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 9)} ${digits.substring(9)}';
    }
    // Otherwise return original with some formatting
    else {
      return phone;
    }
  }

  /// Mask phone number for privacy (e.g., 01******78)
  static String maskPhoneNumber(String phone) {
    if (phone.length >= 10) {
      return phone.substring(0, 2) +
          '*' * (phone.length - 4) +
          phone.substring(phone.length - 2);
    }
    return phone;
  }

  // -------------------- Text Formatters --------------------

  /// Capitalize first letter of each word
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  /// Capitalize first letter only
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // -------------------- File Size Formatter --------------------

  /// Format bytes to human readable (e.g., 1.5 MB)
  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  // -------------------- Duration Formatter --------------------

  /// Format duration as HH:MM:SS
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (duration.inHours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }
}
