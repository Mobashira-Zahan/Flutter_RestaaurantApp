// lib/data/repositories/staff_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/models/staff_model.dart';
import 'package:restaurant/core/constants/table_names.dart';
import 'package:restaurant/core/enums/user_role.dart';
import 'package:restaurant/core/enums/staff_role.dart';

class StaffRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> addStaff(UserModel user, StaffModel staff) async {
    return await _dbHelper.database.then((db) async {
      return await db.transaction((txn) async {
        user.role = UserRole.staff.displayName.toLowerCase();
        final userId = await txn.insert(TableNames.users, user.toMap());
        staff.userId = userId;
        await txn.insert(TableNames.staff, staff.toMap());
        return userId;
      });
    });
  }

  // ✅ staff.id কে staff_id হিসেবে আলাদা করে সিলেক্ট করা হয়েছে
  Future<List<Map<String, dynamic>>> getAllStaffWithDetails() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT u.*, 
             s.id as staff_id, 
             s.user_id,   -- 🔥 এই লাইন add করবে
             s.staff_role, 
             s.salary, 
             s.joining_date, 
             s.shift_start, 
             s.shift_end
      FROM ${TableNames.users} u
      INNER JOIN ${TableNames.staff} s ON u.id = s.user_id
      WHERE u.role = 'staff'
      ORDER BY u.name
    ''');
    return result;
  }

  Future<StaffModel?> getStaffByUserId(int userId) async {
    final maps = await _dbHelper.query(
      TableNames.staff,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) return StaffModel.fromMap(maps.first);
    return null;
  }

  Future<void> updateStaff(UserModel user, StaffModel staff) async {
    await _dbHelper.database.then((db) async {
      await db.transaction((txn) async {
        await txn.update(
          TableNames.users,
          user.toMap(),
          where: 'id = ?',
          whereArgs: [user.id],
        );
        await txn.update(
          TableNames.staff,
          staff.toMap(),
          where: 'id = ?',
          whereArgs: [staff.id],
        );
      });
    });
  }

  Future<int> deleteStaff(int userId) async {
    return await _dbHelper.delete(TableNames.users, 'id = ?', [userId]);
  }
}
