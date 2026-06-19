import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/swa_environment.dart';
import 'auth_token_coordinator.dart';
import 'satellite_auth_interceptor.dart';
import 'token_storage.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  final Dio _dio;
  final TokenStorage _tokenStorage = TokenStorage();

  ApiService() : _dio = Dio(BaseOptions(
    baseUrl: SwaAppConfig.apiBaseUrl,
    connectTimeout: SwaAppConfig.connectTimeout,
    receiveTimeout: SwaAppConfig.receiveTimeout,
    headers: SwaAppConfig.defaultHeaders,
  )) {
    if (SwaAppConfig.enableLogging) {
      print('SWA ApiService baseUrl: ${_dio.options.baseUrl}');
    }
    _dio.interceptors.add(SatelliteAuthInterceptor());
  }

  Future<void> setAuthToken(String token, {String? refreshToken}) async {
    await AuthTokenCoordinator.persistTokens(
      accessToken: token,
      refreshToken: refreshToken,
    );
    await _tokenStorage.writeAccessToken(token);
    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await _tokenStorage.writeRefreshToken(refreshToken);
    }
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  Future<void> clearAuthToken() async {
    await AuthTokenCoordinator.clearSession();
    await _tokenStorage.clearAll();
    _dio.options.headers.remove('Authorization');
  }

  Dio get dio => _dio;

  Future<Response> get(String path) => _dio.get(path);
  Future<Response> post(String path, {dynamic data}) => _dio.post(path, data: data);
  Future<Response> put(String path, {dynamic data}) => _dio.put(path, data: data);
  Future<Response> delete(String path) => _dio.delete(path);
}
