// lib/core/constants/table_names.dart

/// Database table names constants
class TableNames {
  // User related tables
  static const String users = 'users';
  static const String staff = 'staff';
  static const String attendance = 'attendance';

  // Menu related tables
  static const String categories = 'categories';
  static const String menuItems = 'menu_items';

  // Cart and order related tables
  static const String cartItems = 'cart_items';
  static const String orders = 'orders';
  static const String orderItems = 'order_items'; // Junction table for many-to-many
  static const String payments = 'payments';
  static const String invoices = 'invoices';
  static const String deliveries = 'deliveries';

  // Table and booking
  static const String tables = 'tables';
  static const String bookings = 'bookings';

  // Notifications
  static const String notifications = 'notifications';

  // Leave and salary
  static const String leaveRequests = 'leave_requests';
  static const String salaryPayments = 'salary_payments';

  // Common column names (optional but helpful)
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';
}

// Users table columns
class UserColumns {
  static const String table = TableNames.users;
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String password = 'password';
  static const String role = 'role';
  static const String phone = 'phone';
  static const String address = 'address';
  static const String imagePath = 'image_path';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Staff table columns
class StaffColumns {
  static const String table = TableNames.staff;
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String staffRole = 'staff_role';
  static const String salary = 'salary';
  static const String joiningDate = 'joining_date';
  static const String shiftStart = 'shift_start';
  static const String shiftEnd = 'shift_end';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
 
}

// Attendance table columns
class AttendanceColumns {
  static const String table = TableNames.attendance;
  static const String id = 'id';
  static const String staffId = 'staff_id';
  static const String date = 'date';
  static const String checkInTime = 'check_in_time';
  static const String checkOutTime = 'check_out_time';
  static const String status = 'status';
  static const String remarks = 'remarks';
}

// Categories table columns
class CategoryColumns {
  static const String table = TableNames.categories;
  static const String id = 'id';
  static const String name = 'name';
  static const String description = 'description';
  static const String imagePath = 'image_path';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Menu items table columns
class MenuItemColumns {
  static const String table = TableNames.menuItems;
  static const String id = 'id';
  static const String categoryId = 'category_id';
  static const String name = 'name';
  static const String description = 'description';
  static const String price = 'price';
  static const String imagePath = 'image_path';
  static const String isAvailable = 'is_available';
  static const String stockQuantity = 'stock_quantity';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Cart items table columns
class CartItemColumns {
  static const String table = TableNames.cartItems;
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String menuItemId = 'menu_item_id';
  static const String quantity = 'quantity';
  static const String specialInstructions = 'special_instructions';
  static const String addedAt = 'added_at';
}

// Orders table columns
class OrderColumns {
  static const String table = TableNames.orders;
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String orderNumber = 'order_number';
  static const String totalAmount = 'total_amount';
  static const String taxAmount = 'tax_amount';
  static const String deliveryCharge = 'delivery_charge';
  static const String discountAmount = 'discount_amount';
  static const String grandTotal = 'grand_total';
  static const String orderStatus = 'order_status';
  static const String paymentStatus = 'payment_status';
  static const String orderDate = 'order_date';
  static const String deliveryDate = 'delivery_date';
  static const String specialInstructions = 'special_instructions';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Order items table columns
class OrderItemColumns {
  static const String table = TableNames.orderItems;
  static const String id = 'id';
  static const String orderId = 'order_id';
  static const String menuItemId = 'menu_item_id';
  static const String quantity = 'quantity';
  static const String pricePerUnit = 'price_per_unit';
  static const String totalPrice = 'total_price';
  static const String specialInstructions = 'special_instructions';
}

// Payments table columns
class PaymentColumns {
  static const String table = TableNames.payments;
  static const String id = 'id';
  static const String orderId = 'order_id';
  static const String amount = 'amount';
  static const String paymentMethod = 'payment_method';
  static const String paymentStatus = 'payment_status';
  static const String transactionId = 'transaction_id';
  static const String paymentDate = 'payment_date';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Invoices table columns
class InvoiceColumns {
  static const String table = TableNames.invoices;
  static const String id = 'id';
  static const String orderId = 'order_id';
  static const String invoiceNumber = 'invoice_number';
  static const String invoiceDate = 'invoice_date';
  static const String pdfPath = 'pdf_path';
  static const String createdAt = 'created_at';
}

// Deliveries table columns
class DeliveryColumns {
  static const String table = TableNames.deliveries;
  static const String id = 'id';
  static const String orderId = 'order_id';
  static const String deliveryAddress = 'delivery_address';
  static const String contactPhone = 'contact_phone';
  static const String contactName = 'contact_name';
  static const String deliveryInstructions = 'delivery_instructions';
  static const String deliveryStatus = 'delivery_status';
  static const String assignedStaffId = 'assigned_staff_id';
  static const String estimatedDeliveryTime = 'estimated_delivery_time';
  static const String actualDeliveryTime = 'actual_delivery_time';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Tables (restaurant tables) columns
class TableColumns {
  static const String table = TableNames.tables;
  static const String id = 'id';
  static const String tableNumber = 'table_number';
  static const String capacity = 'capacity';
  static const String status = 'status';
  static const String location = 'location';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Bookings table columns
class BookingColumns {
  static const String table = TableNames.bookings;
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String tableId = 'table_id';
  static const String bookingDate = 'booking_date';
  static const String bookingTime = 'booking_time';
  static const String guestCount = 'guest_count';
  static const String specialRequests = 'special_requests';
  static const String status = 'status';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

// Notifications table columns
class NotificationColumns {
  static const String table = TableNames.notifications;
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String title = 'title';
  static const String body = 'body';
  static const String type = 'type';
  static const String isRead = 'is_read';
  static const String data = 'data';
  static const String createdAt = 'created_at';
}

// Leave requests table columns
class LeaveRequestColumns {
  static const String table = TableNames.leaveRequests;
  static const String id = 'id';
  static const String staffId = 'staff_id';
  static const String startDate = 'start_date';
  static const String endDate = 'end_date';
  static const String reason = 'reason';
  static const String status = 'status';
  static const String appliedAt = 'applied_at';
  static const String reviewedAt = 'reviewed_at';
}

// Salary payments table columns
class SalaryPaymentColumns {
  static const String table = TableNames.salaryPayments;
  static const String id = 'id';
  static const String staffId = 'staff_id';
  static const String amount = 'amount';
  static const String month = 'month';
  static const String paymentDate = 'payment_date';
  static const String notes = 'notes';
  static const String createdAt = 'created_at';
}