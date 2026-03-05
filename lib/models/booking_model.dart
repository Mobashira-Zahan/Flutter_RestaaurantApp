// lib/models/booking_model.dart

class BookingModel {
  int? id;
  int userId;
  int tableId;
  String bookingDate; // YYYY-MM-DD
  String bookingTime; // HH:MM
  int guestCount;
  String? specialRequests;
  String status; // confirmed, cancelled, completed etc.
  String createdAt;
  String? updatedAt;

  BookingModel({
    this.id,
    required this.userId,
    required this.tableId,
    required this.bookingDate,
    required this.bookingTime,
    required this.guestCount,
    this.specialRequests,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'],
      userId: map['user_id'],
      tableId: map['table_id'],
      bookingDate: map['booking_date'],
      bookingTime: map['booking_time'],
      guestCount: map['guest_count'],
      specialRequests: map['special_requests'],
      status: map['status'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'table_id': tableId,
      'booking_date': bookingDate,
      'booking_time': bookingTime,
      'guest_count': guestCount,
      'special_requests': specialRequests,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}