import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_storage.dart';

class TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';

  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_accessTokenKey, access);
    await preferences.setString(_refreshTokenKey, refresh);
  }

  static Future<String?> getAccessToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_refreshTokenKey);
  }

  static Future<void> saveUserData(String jsonString) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userKey, jsonString);
  }

  static Future<String?> getUserData() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_userKey);
  }

  static Future<void> clearAll() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_userKey);
    await AuthStorage.clearTokens();
  }
}
