import 'package:dio/dio.dart';

import 'auth_token_coordinator.dart';

/// Bearer + refresh automatique sur 401 (Sikapi).
class SatelliteAuthInterceptor extends Interceptor {
  static const List<String> publicPaths = [
    '/auth/register',
    '/auth/login',
    '/auth/check-identifier',
    '/auth/refresh',
    '/auth/verify-phone',
    '/auth/resend-phone-code',
    '/auth/verify-email',
    '/health',
    '/',
  ];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final isPublic = publicPaths.any((p) => p == '/' ? path == '/' : path.startsWith(p));
    if (!isPublic) {
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        print('[SatelliteAuth] ⚠️ Aucun token disponible pour ${options.path}');
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final is401 = err.response?.statusCode == 401;
    final isRefreshCall = err.requestOptions.path.contains('/auth/refresh');

    if (is401 && !isRefreshCall) {
      print('[SatelliteAuth] 401 sur ${err.requestOptions.path} — tentative refresh');
      final newToken = await AuthTokenCoordinator.refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        try {
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $newToken';
          // FormData ne peut pas être relu — reconstruire le Dio SANS intercepteur
          // pour éviter une boucle infinie de retry sur 401.
          final retryDio = Dio(
            BaseOptions(
              baseUrl: opts.baseUrl,
              connectTimeout: opts.connectTimeout,
              receiveTimeout: opts.receiveTimeout,
            ),
          );
          final retry = await retryDio.request(
            opts.path,
            data: opts.data,
            queryParameters: opts.queryParameters,
            options: Options(
              method: opts.method,
              headers: opts.headers,
              contentType: opts.contentType,
              responseType: opts.responseType,
            ),
          );
          return handler.resolve(retry);
        } catch (e) {
          print('[SatelliteAuth] Retry échoué: $e');
        }
      }
    }
    handler.next(err);
  }
}
