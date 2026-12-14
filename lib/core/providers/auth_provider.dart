import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/push_token_service.dart';
import '../services/swa_auth_service.dart';
import '../services/sika_sso_service.dart';
import '../services/api_service.dart';
import '../config/swa_environment.dart';
import '../models/auth_models.dart';

// Provider pour le service d'authentification SWA
final swaAuthServiceProvider = Provider<SwaAuthService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SwaAuthService(apiService);
});

// État d'authentification
class AuthState {
  final bool isAuthenticated;
  final bool isInitialized;
  final User? user;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.isInitialized = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isInitialized,
    User? user,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isInitialized: isInitialized ?? this.isInitialized,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

// Provider pour l'état d'authentification
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(swaAuthServiceProvider));
});

// Notifier pour gérer l'état d'authentification
class AuthNotifier extends StateNotifier<AuthState> {
  final SwaAuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // 1) Tenter SSO si ouverture depuis Sîka (web: token dans l'URL)
      String? initialUrl;
      Map<String, dynamic>? linkArgs;
      if (kIsWeb) {
        try {
          initialUrl = Uri.base.toString();
        } catch (_) {}
      } else {
        try {
          final uri = await AppLinks().getInitialLink();
          if (uri != null) {
            initialUrl = uri.toString();
            linkArgs = uri.queryParameters;
          }
        } catch (_) {}
      }
      final sso = SikaSSOService();
      sso.initialize(apiBaseUrl: SwaAppConfig.apiBaseUrl);
      final ssoSuccess = await sso.autoLoginViaSSO(
        initialUrl: initialUrl,
        arguments: linkArgs,
      );
      if (ssoSuccess) {
        await _authService.initializeAuth();
        final user = await _authService.getCurrentUser();
        state = state.copyWith(
          isAuthenticated: true,
          isInitialized: true,
          user: user,
        );
        return;
      }
      // 2) Sinon session existante (connexion directe)
      await _authService.initializeAuth();
      final isLoggedIn = await _authService.isLoggedIn();
      final user = isLoggedIn ? await _authService.getCurrentUser() : null;
      state = state.copyWith(
        isAuthenticated: isLoggedIn,
        isInitialized: true,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        isInitialized: true,
        error: e.toString(),
      );
    }
  }

  Future<void> login(String email, String password, {String? countryCode}) async {
    try {
      state = state.copyWith(error: null);
      
      final cc = countryCode?.trim();
      final loginData = UserLogin(
        email: email,
        password: password,
        countryCode: (cc == null || cc.isEmpty) ? null : cc,
      );
      final tokenResponse = await _authService.login(loginData);
      
      // Récupérer les données utilisateur après connexion
      final user = await _authService.getCurrentUser();
      
      state = state.copyWith(
        isAuthenticated: true,
        user: user,
        error: null,
      );
      PushTokenService.syncToken();
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
        error: e.toString(),
      );
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (e) {
      print('AuthNotifier: logout service error (ignored): $e');
    } finally {
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
        error: null,
      );
    }
  }

  Future<void> refreshUser() async {
    try {
      final user = await _authService.getCurrentUser();
      state = state.copyWith(
        user: user,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
