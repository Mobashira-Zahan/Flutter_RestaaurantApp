// lib/providers/booking_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/booking_repo.dart';
import 'package:restaurant/models/booking_model.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepo _bookingRepo = BookingRepo();

  List<BookingModel> _bookings = [];
  BookingModel? _currentBooking;
  bool _isLoading = false;
  String? _error;

  List<BookingModel> get bookings => _bookings;
  BookingModel? get currentBooking => _currentBooking;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBookingsForUser(int userId) async {
    _setLoading(true);
    try {
      _bookings = await _bookingRepo.getBookingsByUser(userId);
    } catch (e) {
      _error = 'Failed to load bookings: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllBookings() async {
    _setLoading(true);
    try {
      _bookings = await _bookingRepo.getAllBookings();
    } catch (e) {
      _error = 'Failed to load bookings: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadBookingDetails(int bookingId) async {
    _setLoading(true);
    try {
      _currentBooking = await _bookingRepo.getBookingById(bookingId);
    } catch (e) {
      _error = 'Failed to load booking details: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<int> createBooking(BookingModel booking) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _bookingRepo.createBooking(booking);
      if (id > 0) {
        booking.id = id;
        _bookings.add(booking);
        _currentBooking = booking;
      }
      return id;
    } catch (e) {
      _error = 'Failed to create booking: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateBookingStatus(int bookingId, String status) async {
    _setLoading(true);
    try {
      await _bookingRepo.updateBookingStatus(bookingId, status);
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index].status = status;
      }
      if (_currentBooking?.id == bookingId) {
        _currentBooking?.status = status;
      }
    } catch (e) {
      _error = 'Failed to update booking status: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    _setLoading(true);
    try {
      await _bookingRepo.cancelBooking(bookingId);
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index].status = 'cancelled';
      }
      if (_currentBooking?.id == bookingId) {
        _currentBooking?.status = 'cancelled';
      }
    } catch (e) {
      _error = 'Failed to cancel booking: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}