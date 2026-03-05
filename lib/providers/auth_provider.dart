// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/auth_repo.dart';
import 'package:restaurant/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepo _authRepo = AuthRepo();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      final user = await _authRepo.login(email, password);
      if (user != null) {
        print('✅ AuthProvider.login: role = ${user.role}');
        _currentUser = user;
        await _authRepo.saveSession(user);
        _setLoading(false);
        return true;
      } else {
        _error = 'Invalid email or password';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = 'Login failed: $e';
      _setLoading(false);
      return false;
    }
  }

  Future<void> autoLogin() async {
    _setLoading(true);
    try {
      final user = await _authRepo.autoLogin();
      _currentUser = user;
      if (user != null) {
        print('🔄 AuthProvider.autoLogin: role = ${user.role}');
      }
    } catch (e) {
      _error = 'Auto login failed: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authRepo.logout();
      _currentUser = null;
    } catch (e) {
      _error = 'Logout failed: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(UserModel user) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _authRepo.register(user);
      if (id > 0) {
        user.id = id;
        _currentUser = user;
        await _authRepo.saveSession(user);
        _setLoading(false);
        return true;
      } else {
        _error = 'Registration failed';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _error = 'Registration error: $e';
      _setLoading(false);
      return false;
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
