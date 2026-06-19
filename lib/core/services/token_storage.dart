import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String accessTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> writeAccessToken(String token) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(accessTokenKey, token);
      return;
    }
    await _secure.write(key: accessTokenKey, value: token);
  }

  Future<String?> readAccessToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(accessTokenKey);
    }
    return _secure.read(key: accessTokenKey);
  }

  Future<void> writeRefreshToken(String token) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(refreshTokenKey, token);
      return;
    }
    await _secure.write(key: refreshTokenKey, value: token);
  }

  Future<String?> readRefreshToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(refreshTokenKey);
    }
    return _secure.read(key: refreshTokenKey);
  }

  Future<void> writeUserJson(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userDataKey, json);
  }

  Future<String?> readUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userDataKey);
  }

  Future<void> clearAll() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(accessTokenKey);
      await prefs.remove(refreshTokenKey);
      await prefs.remove(userDataKey);
      return;
    }

    await _secure.delete(key: accessTokenKey);
    await _secure.delete(key: refreshTokenKey);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userDataKey);
  }

  Future<void> migrateFromSharedPreferencesIfNeeded() async {
    if (kIsWeb) return;

    final prefs = await SharedPreferences.getInstance();
    final legacyToken = prefs.getString(accessTokenKey);
    final legacyRefresh = prefs.getString(refreshTokenKey);

    if (legacyToken != null && (await readAccessToken()) == null) {
      await writeAccessToken(legacyToken);
      await prefs.remove(accessTokenKey);
    }

    if (legacyRefresh != null && (await readRefreshToken()) == null) {
      await writeRefreshToken(legacyRefresh);
      await prefs.remove(refreshTokenKey);
    }
  }
}
