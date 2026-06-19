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
    final isPublic = publicPaths.any((p) => options.path.startsWith(p));
    if (!isPublic) {
      var token = await AuthTokenCoordinator.readAccessToken();
      if (token != null &&
          token.isNotEmpty &&
          AuthTokenCoordinator.isAccessTokenExpired(token)) {
        token = await AuthTokenCoordinator.refreshAccessToken();
      }
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final is401 = err.response?.statusCode == 401;
    final isRefreshCall = err.requestOptions.path.contains('/auth/refresh');

    if (is401 && !isRefreshCall) {
      final newToken = await AuthTokenCoordinator.refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        try {
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $newToken';
          // Utiliser la baseUrl de la requête originale pour le retry
          final retryDio = Dio(BaseOptions(baseUrl: opts.baseUrl));
          final retry = await retryDio.fetch(opts);
          return handler.resolve(retry);
        } catch (_) {}
      }
    }
    handler.next(err);
  }
}
