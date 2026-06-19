
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/swa_environment.dart';

/// JWT Sikapi : access + refresh, clés alignées app Sîka (`auth_token`, `refresh_token`).
class AuthTokenCoordinator {
  AuthTokenCoordinator._();

  static const String accessTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String legacyAccessKey = 'sika_auth_token';

  static Completer<String?>? _refreshInFlight;

  static Future<String?> readAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final unified = prefs.getString(accessTokenKey)?.trim();
    if (unified != null && unified.isNotEmpty) return unified;
    final legacy = prefs.getString(legacyAccessKey)?.trim();
    return (legacy != null && legacy.isNotEmpty) ? legacy : null;
  }

  static Future<String?> readRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(refreshTokenKey)?.trim();
    return (t != null && t.isNotEmpty) ? t : null;
  }

  static Future<void> persistTokens({
    String? accessToken,
    String? refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (accessToken != null && accessToken.trim().isNotEmpty) {
      await prefs.setString(accessTokenKey, accessToken.trim());
      await prefs.remove(legacyAccessKey);
    }
    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await prefs.setString(refreshTokenKey, refreshToken.trim());
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(accessTokenKey);
    await prefs.remove(refreshTokenKey);
    await prefs.remove(legacyAccessKey);
    await prefs.remove('user_data');
    await prefs.remove('sika_user_data');
  }

  static bool isAccessTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return true;
      final normalized = base64Url.normalize(parts[1]);
      final payload = json.decode(utf8.decode(base64Url.decode(normalized)));
      if (payload is! Map) return true;
      final exp = payload['exp'];
      if (exp is! num) return true;
      return DateTime.now().millisecondsSinceEpoch >= exp.toInt() * 1000 - 60000;
    } catch (_) {
      return true;
    }
  }

  static Future<String?> ensureFreshAccessToken({bool forceRefresh = false}) async {
    final current = await readAccessToken();
    if (!forceRefresh &&
        current != null &&
        current.isNotEmpty &&
        !isAccessTokenExpired(current)) {
      return current;
    }
    return refreshAccessToken();
  }

  /// POST /auth/refresh — une seule requête concurrente.
  static Future<String?> refreshAccessToken() async {
    if (_refreshInFlight != null) return _refreshInFlight!.future;
    final completer = Completer<String?>();
    _refreshInFlight = completer;

    try {
      final refresh = await readRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        completer.complete(null);
        return null;
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: SwaAppConfig.apiBaseUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refresh},
      );

      if (response.statusCode != 200 || response.data == null) {
        await clearSession();
        completer.complete(null);
        return null;
      }

      final data = response.data!;
      final access = (data['access_token'] ?? data['accessToken'])?.toString();
      final newRefresh = (data['refresh_token'] ?? data['refreshToken'])?.toString();
      if (access == null || access.isEmpty) {
        await clearSession();
        completer.complete(null);
        return null;
      }

      await persistTokens(accessToken: access, refreshToken: newRefresh);
      completer.complete(access);
      return access;
    } catch (_) {
      await clearSession();
      completer.complete(null);
      return null;
    } finally {
      _refreshInFlight = null;
    }
  }
}
