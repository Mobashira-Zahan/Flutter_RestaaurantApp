// lib/data/local/prefs_helper.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurant/core/constants/app_constants.dart';

class PrefsHelper {
  static final PrefsHelper _instance = PrefsHelper._internal();
  factory PrefsHelper() => _instance;
  PrefsHelper._internal();

  static SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> setUserId(int? id) async {
    final prefs = await this.prefs;
    if (id != null) {
      await prefs.setInt(AppConstants.prefUserId, id);
      print('📝 PrefsHelper: userId saved = $id');
    } else {
      await prefs.remove(AppConstants.prefUserId);
    }
  }

  Future<int?> getUserId() async {
    final prefs = await this.prefs;
    return prefs.getInt(AppConstants.prefUserId);
  }

  Future<void> setUserRole(String? role) async {
    final prefs = await this.prefs;
    if (role != null) {
      await prefs.setString(AppConstants.prefUserRole, role);
      print('📝 PrefsHelper: role saved = $role');
    } else {
      await prefs.remove(AppConstants.prefUserRole);
    }
  }

  Future<String?> getUserRole() async {
    final prefs = await this.prefs;
    final role = prefs.getString(AppConstants.prefUserRole);
    print('📖 PrefsHelper: role loaded = $role');
    return role;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await this.prefs;
    await prefs.setBool(AppConstants.prefIsLoggedIn, value);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await this.prefs;
    return prefs.getBool(AppConstants.prefIsLoggedIn) ?? false;
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await this.prefs;
    await prefs.setString(AppConstants.prefThemeMode, mode);
  }

  Future<String?> getThemeMode() async {
    final prefs = await this.prefs;
    return prefs.getString(AppConstants.prefThemeMode);
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await this.prefs;
    await prefs.setString(AppConstants.prefLanguage, lang);
  }

  Future<String?> getLanguage() async {
    final prefs = await this.prefs;
    return prefs.getString(AppConstants.prefLanguage);
  }

  Future<void> setFirstLaunch(bool value) async {
    final prefs = await this.prefs;
    await prefs.setBool(AppConstants.prefFirstLaunch, value);
  }

  Future<bool> isFirstLaunch() async {
    final prefs = await this.prefs;
    return prefs.getBool(AppConstants.prefFirstLaunch) ?? true;
  }

  Future<void> clear() async {
    final prefs = await this.prefs;
    await prefs.clear();
    print('🧹 PrefsHelper: cleared all');
  }

  // Generic methods
  Future<void> setString(String key, String value) async {
    final prefs = await this.prefs;
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await this.prefs;
    return prefs.getString(key);
  }

  Future<void> setInt(String key, int value) async {
    final prefs = await this.prefs;
    await prefs.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    final prefs = await this.prefs;
    return prefs.getInt(key);
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await this.prefs;
    await prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await this.prefs;
    return prefs.getBool(key);
  }

  Future<void> setDouble(String key, double value) async {
    final prefs = await this.prefs;
    await prefs.setDouble(key, value);
  }

  Future<double?> getDouble(String key) async {
    final prefs = await this.prefs;
    return prefs.getDouble(key);
  }

  Future<Set<String>> getKeys() async {
    final prefs = await this.prefs;
    return prefs.getKeys();
  }

  Future<bool> containsKey(String key) async {
    final prefs = await this.prefs;
    return prefs.containsKey(key);
  }

  Future<void> remove(String key) async {
    final prefs = await this.prefs;
    await prefs.remove(key);
  }
}
