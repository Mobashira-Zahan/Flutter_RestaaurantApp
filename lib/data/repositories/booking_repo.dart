// lib/data/repositories/booking_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/booking_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class BookingRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createBooking(BookingModel booking) async {
    return await _dbHelper.insert(TableNames.bookings, booking.toMap());
  }

  Future<List<BookingModel>> getBookingsByUser(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.bookings,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'booking_date DESC, booking_time DESC',
    );
    return maps.map((map) => BookingModel.fromMap(map)).toList();
  }

  Future<List<BookingModel>> getAllBookings() async {
    final maps = await _dbHelper.queryAll(TableNames.bookings);
    return maps.map((map) => BookingModel.fromMap(map)).toList();
  }

  Future<BookingModel?> getBookingById(int id) async {
    final maps = await _dbHelper.query(
      TableNames.bookings,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return BookingModel.fromMap(maps.first);
    return null;
  }

  Future<int> updateBookingStatus(int bookingId, String status) async {
    return await _dbHelper.update(
      TableNames.bookings,
      {'status': status},
      'id = ?',
      [bookingId],
    );
  }

  Future<int> cancelBooking(int bookingId) async {
    return await _dbHelper.update(
      TableNames.bookings,
      {'status': 'cancelled'},
      'id = ?',
      [bookingId],
    );
  }
}