// lib/data/repositories/auth_repo.dart

import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/data/local/prefs_helper.dart';
import 'package:restaurant/models/user_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class AuthRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final PrefsHelper _prefsHelper = PrefsHelper();

  /// Login method for Admin, Staff, or User
  Future<UserModel?> login(String email, String password) async {
    // 1️⃣ Query user by email and password
    final users = await _dbHelper.query(
      TableNames.users,
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (users.isEmpty) {
      print('❌ Login failed: invalid email or password');
      return null;
    }

    final userMap = Map<String, dynamic>.from(users.first);
    userMap['role'] = userMap['role']?.toString().toLowerCase() ?? '';

    // 2️⃣ Staff check: must have a corresponding staff entry
    if (userMap['role'] == 'staff') {
      final staffList = await _dbHelper.query(
        TableNames.staff,
        where: 'user_id = ?',
        whereArgs: [userMap['id']],
      );

      if (staffList.isEmpty) {
        print('❌ Login failed: staff table link missing');
        return null;
      }
    }

    print('✅ Login success: ${userMap['role']}');
    return UserModel.fromMap(userMap);
  }

  /// Register new user
  Future<int> register(UserModel user) async {
    return await _dbHelper.insert(TableNames.users, user.toMap());
  }

  /// Save session in local prefs
  Future<void> saveSession(UserModel user) async {
    await _prefsHelper.setUserId(user.id);
    await _prefsHelper.setUserRole(user.role.toLowerCase());
    await _prefsHelper.setLoggedIn(true);
    print('💾 AuthRepo.saveSession: role saved = ${user.role}');
  }

  /// Auto-login from saved session
  Future<UserModel?> autoLogin() async {
    final isLoggedIn = await _prefsHelper.isLoggedIn();
    if (!isLoggedIn) return null;

    final userId = await _prefsHelper.getUserId();
    if (userId == null) return null;

    final users = await _dbHelper.query(
      TableNames.users,
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (users.isEmpty) return null;

    final userMap = Map<String, dynamic>.from(users.first);
    userMap['role'] = userMap['role']?.toString().toLowerCase() ?? '';

    // Staff check
    if (userMap['role'] == 'staff') {
      final staffList = await _dbHelper.query(
        TableNames.staff,
        where: 'user_id = ?',
        whereArgs: [userMap['id']],
      );

      if (staffList.isEmpty) {
        print('❌ Auto-login failed: staff table link missing');
        return null;
      }
    }

    print('🔄 AuthRepo.autoLogin: role = ${userMap['role']}');
    return UserModel.fromMap(userMap);
  }

  /// Logout user and clear prefs
  Future<void> logout() async {
    await _prefsHelper.clear();
    print('🔓 User logged out');
  }
}
