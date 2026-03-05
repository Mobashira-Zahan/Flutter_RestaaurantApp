// lib/data/local/database_helper.dart

import 'package:flutter/widgets.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/constants/app_constants.dart';
import 'package:restaurant/core/enums/user_role.dart';
import 'package:restaurant/core/enums/staff_role.dart'; // ✅ added for StaffRole

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    WidgetsFlutterBinding.ensureInitialized();

    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, AppConstants.databaseName);
    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _insertDefaultData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE ${TableNames.menuItems} ADD COLUMN stock_quantity INTEGER DEFAULT 0',
      );
    }

    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE leave_requests (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          staff_id INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          reason TEXT,
          status TEXT NOT NULL DEFAULT 'pending',
          applied_at TEXT NOT NULL,
          reviewed_at TEXT,
          FOREIGN KEY (staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE salary_payments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          staff_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          month TEXT NOT NULL,
          payment_date TEXT NOT NULL,
          notes TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 4) {
      // Admin check/create
      final admin = await db.query(
        TableNames.users,
        where: 'email = ?',
        whereArgs: ['admin@gmail.com'],
      );

      if (admin.isEmpty) {
        await db.insert(TableNames.users, {
          'name': 'Admin',
          'email': 'admin@gmail.com',
          'password': 'admin@pass',
          'role': UserRole.admin.displayName.toLowerCase(),
          'created_at': DateTime.now().toIso8601String(),
        });
      } else if (admin.first['role'] !=
          UserRole.admin.displayName.toLowerCase()) {
        await db.update(
          TableNames.users,
          {'role': UserRole.admin.displayName.toLowerCase()},
          where: 'email = ?',
          whereArgs: ['admin@gmail.com'],
        );
      }

      // Staff without user
      final staffWithoutUser = await db.rawQuery('''
        SELECT s.id AS staff_id
        FROM ${TableNames.staff} s
        LEFT JOIN ${TableNames.users} u ON s.user_id = u.id
        WHERE u.id IS NULL
      ''');

      List<Map<String, dynamic>> existingStaffUser = await db.query(
        TableNames.users,
        where: 'email = ?',
        whereArgs: ['staff@restaurant.com'],
      );

      int staffUserId;

      if (existingStaffUser.isEmpty) {
        staffUserId = await db.insert(TableNames.users, {
          'name': 'Staff',
          'email': 'staff@restaurant.com',
          'password': 'staff123',
          'role': UserRole.staff.displayName.toLowerCase(),
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        staffUserId = existingStaffUser.first['id'] as int;
      }

      for (var s in staffWithoutUser) {
        int staffId = s['staff_id'] as int;
        await db.update(
          TableNames.staff,
          {'user_id': staffUserId},
          where: 'id = ?',
          whereArgs: [staffId],
        );
      }
    }
  }

  Future<void> _createTables(Database db) async {
    // Users table
    await db.execute('''
      CREATE TABLE ${TableNames.users} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    // Staff table
    await db.execute('''
      CREATE TABLE ${TableNames.staff} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        staff_role TEXT NOT NULL,
        salary REAL,
        joining_date TEXT NOT NULL,
        shift_start TEXT,
        shift_end TEXT,
        FOREIGN KEY (user_id) REFERENCES ${TableNames.users}(id) ON DELETE CASCADE
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE ${TableNames.attendance} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        staff_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        check_in_time TEXT,
        check_out_time TEXT,
        status TEXT NOT NULL,
        remarks TEXT,
        FOREIGN KEY (staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE CASCADE
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE ${TableNames.categories} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    // Menu items table
    await db.execute('''
      CREATE TABLE ${TableNames.menuItems} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        image_path TEXT,
        is_available INTEGER DEFAULT 1,
        stock_quantity INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (category_id) REFERENCES ${TableNames.categories}(id) ON DELETE CASCADE
      )
    ''');

    // Cart items table
    await db.execute('''
      CREATE TABLE ${TableNames.cartItems} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        menu_item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        special_instructions TEXT,
        added_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${TableNames.users}(id) ON DELETE CASCADE,
        FOREIGN KEY (menu_item_id) REFERENCES ${TableNames.menuItems}(id) ON DELETE CASCADE
      )
    ''');

    // Orders table
    await db.execute('''
      CREATE TABLE ${TableNames.orders} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        order_number TEXT NOT NULL UNIQUE,
        total_amount REAL NOT NULL,
        tax_amount REAL NOT NULL,
        delivery_charge REAL,
        discount_amount REAL DEFAULT 0,
        grand_total REAL NOT NULL,
        order_status TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        order_date TEXT NOT NULL,
        delivery_date TEXT,
        special_instructions TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES ${TableNames.users}(id) ON DELETE CASCADE
      )
    ''');

    // Order items table
    await db.execute('''
      CREATE TABLE ${TableNames.orderItems} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        menu_item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price_per_unit REAL NOT NULL,
        total_price REAL NOT NULL,
        special_instructions TEXT,
        FOREIGN KEY (order_id) REFERENCES ${TableNames.orders}(id) ON DELETE CASCADE,
        FOREIGN KEY (menu_item_id) REFERENCES ${TableNames.menuItems}(id) ON DELETE CASCADE
      )
    ''');

    // Payments table
    await db.execute('''
      CREATE TABLE ${TableNames.payments} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL UNIQUE,
        amount REAL NOT NULL,
        payment_method TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        transaction_id TEXT,
        payment_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (order_id) REFERENCES ${TableNames.orders}(id) ON DELETE CASCADE
      )
    ''');

    // Invoices table
    await db.execute('''
      CREATE TABLE ${TableNames.invoices} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL UNIQUE,
        invoice_number TEXT NOT NULL UNIQUE,
        invoice_date TEXT NOT NULL,
        pdf_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES ${TableNames.orders}(id) ON DELETE CASCADE
      )
    ''');

    // Deliveries table
    await db.execute('''
      CREATE TABLE ${TableNames.deliveries} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL UNIQUE,
        delivery_address TEXT NOT NULL,
        contact_phone TEXT NOT NULL,
        contact_name TEXT NOT NULL,
        delivery_instructions TEXT,
        delivery_status TEXT NOT NULL,
        assigned_staff_id INTEGER,
        estimated_delivery_time TEXT,
        actual_delivery_time TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (order_id) REFERENCES ${TableNames.orders}(id) ON DELETE CASCADE,
        FOREIGN KEY (assigned_staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE SET NULL
      )
    ''');

    // Tables (restaurant tables)
    await db.execute('''
      CREATE TABLE ${TableNames.tables} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_number TEXT NOT NULL UNIQUE,
        capacity INTEGER NOT NULL,
        status TEXT NOT NULL,
        location TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    // Bookings table
    await db.execute('''
      CREATE TABLE ${TableNames.bookings} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        table_id INTEGER NOT NULL,
        booking_date TEXT NOT NULL,
        booking_time TEXT NOT NULL,
        guest_count INTEGER NOT NULL,
        special_requests TEXT,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES ${TableNames.users}(id) ON DELETE CASCADE,
        FOREIGN KEY (table_id) REFERENCES ${TableNames.tables}(id) ON DELETE CASCADE
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE ${TableNames.notifications} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        data TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${TableNames.users}(id) ON DELETE CASCADE
      )
    ''');

    // Leave requests table
    await db.execute('''
      CREATE TABLE leave_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        staff_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        reason TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        applied_at TEXT NOT NULL,
        reviewed_at TEXT,
        FOREIGN KEY (staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE CASCADE
      )
    ''');

    // Salary payments table
    await db.execute('''
      CREATE TABLE salary_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        staff_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        month TEXT NOT NULL,
        payment_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (staff_id) REFERENCES ${TableNames.staff}(id) ON DELETE CASCADE
      )
    ''');

    
  }

  Future<void> _insertDefaultData(Database db) async {
    List<Map<String, dynamic>> users = await db.query(TableNames.users);
    if (users.isEmpty) {
      // Insert admin
      await db.insert(TableNames.users, {
        'name': 'Admin',
        'email': 'admin@gmail.com',
        'password': 'admin@pass',
        'role': UserRole.admin.displayName.toLowerCase(),
        'phone': null,
        'address': null,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': null,
      });

      // Insert default user
      await db.insert(TableNames.users, {
        'name': 'User',
        'email': 'user@gmail.com',
        'password': 'user123',
        'role': UserRole.user.displayName.toLowerCase(),
        'phone': null,
        'address': null,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': null,
      });

      // 🆕 Insert default staff user and staff record
      final staffUserId = await db.insert(TableNames.users, {
        'name': 'Staff',
        'email': 'staff@restaurant.com',
        'password': 'staff123',
        'role': UserRole.staff.displayName.toLowerCase(),
        'phone': null,
        'address': null,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': null,
      });

      await db.insert(TableNames.staff, {
        'user_id': staffUserId,
        'staff_role': StaffRole.waiter.name, // default role
        'salary': null,
        'joining_date': DateTime.now().toIso8601String(),
        'shift_start': null,
        'shift_end': null,
      });
    }
  }

  // Generic CRUD methods
  Future<int> insert(String table, Map<String, dynamic> data) async {
    Database db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    Database db = await database;
    return await db.query(table);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    Database db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> data,
    String where,
    List<dynamic> whereArgs,
  ) async {
    Database db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table,
    String where,
    List<dynamic> whereArgs,
  ) async {
    Database db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<int> rawInsert(String sql, [List<dynamic>? arguments]) async {
    Database db = await database;
    return await db.rawInsert(sql, arguments);
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<dynamic>? arguments,
  ]) async {
    Database db = await database;
    return await db.rawQuery(sql, arguments);
  }

  Future<int> rawUpdate(String sql, [List<dynamic>? arguments]) async {
    Database db = await database;
    return await db.rawUpdate(sql, arguments);
  }

  Future<int> rawDelete(String sql, [List<dynamic>? arguments]) async {
    Database db = await database;
    return await db.rawDelete(sql, arguments);
  }

  Future<void> close() async {
    Database db = await database;
    await db.close();
  }
}
