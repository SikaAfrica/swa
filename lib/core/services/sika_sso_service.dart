// Service SSO pour SWA - Connexion rapide depuis Sika
// Support web et mobile avec deep links
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/swa_environment.dart';
import '../models/sika_user_model.dart';
import 'auth_token_coordinator.dart';
import 'token_storage.dart';

/// Service SSO pour les applications satellites SWA
/// 
/// Ce service permet de :
/// - Récupérer le token SSO depuis le deep link (web/mobile)
/// - Valider le token auprès de l'API Sika centrale
/// - Connecter automatiquement l'utilisateur
/// - Gérer la session utilisateur
/// 
/// Note: L'app supporte aussi la connexion directe via SikaAuthIntegration
class SikaSSOService {
  static final SikaSSOService _instance = SikaSSOService._internal();
  factory SikaSSOService() => _instance;
  SikaSSOService._internal();

  late Dio _dio;
  static const String _ssoTokenKey = 'sika_sso_token';
  static const String _ssoSourceKey = 'sika_sso_source';
  static const String _ssoTimestampKey = 'sika_sso_timestamp';
  static const String _authTokenKey = 'sika_auth_token';
  static const String _userDataKey = 'sika_user_data';
  
  String? _sikaApiBaseUrl;

  /// Initialiser le service
  void initialize({String? apiBaseUrl}) {
    _sikaApiBaseUrl = apiBaseUrl ?? SwaAppConfig.apiBaseUrl;
    
    _dio = Dio(BaseOptions(
      baseUrl: _sikaApiBaseUrl!,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-App-Name': 'swa',
        'X-App-Version': '1.0.0',
      },
    ));

    // Intercepteur pour la gestion des erreurs
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        if (kDebugMode) {
          print('SSO Error: ${error.message}');
        }
        if (error.response?.statusCode == 401) {
          clearSSOToken();
        }
        handler.next(error);
      },
    ));
  }

  /// Récupérer le token SSO depuis l'URL (web) ou les arguments (mobile)
  Future<String?> getSSOTokenFromDeepLink({
    String? initialUrl,
    Map<String, dynamic>? arguments,
  }) async {
    try {
      // Pour web
      if (kIsWeb && initialUrl != null) {
        final uri = Uri.parse(initialUrl);
        final token = uri.queryParameters['sso_token'];
        final source = uri.queryParameters['source'];
        final timestamp = uri.queryParameters['timestamp'];
        
        if (token != null && source == 'sika') {
          if (timestamp != null) {
            final tokenTime = int.tryParse(timestamp) ?? 0;
            final now = DateTime.now().millisecondsSinceEpoch;
            final diff = now - tokenTime;
            
            if (diff > 5 * 60 * 1000) {
              if (kDebugMode) {
                print('⚠️ SSO: Token trop ancien (${diff}ms)');
              }
              return null;
            }
          }
          
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_ssoTokenKey, token);
          await prefs.setString(_ssoSourceKey, source!);
          if (timestamp != null) {
            await prefs.setString(_ssoTimestampKey, timestamp);
          }
          
          if (kDebugMode) {
            print('✅ SSO: Token récupéré depuis URL web');
          }
          
          return token;
        }
      }
      
      // Pour mobile
      if (!kIsWeb && arguments != null) {
        final token = arguments['sso_token'] as String?;
        final source = arguments['source'] as String?;
        final timestamp = arguments['timestamp'] as String?;
        
        if (token != null && source == 'sika') {
          if (timestamp != null) {
            final tokenTime = int.tryParse(timestamp) ?? 0;
            final now = DateTime.now().millisecondsSinceEpoch;
            final diff = now - tokenTime;
            
            if (diff > 5 * 60 * 1000) {
              if (kDebugMode) {
                print('⚠️ SSO: Token trop ancien');
              }
              return null;
            }
          }
          
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_ssoTokenKey, token);
          await prefs.setString(_ssoSourceKey, source!);
          if (timestamp != null) {
            await prefs.setString(_ssoTimestampKey, timestamp);
          }
          
          if (kDebugMode) {
            print('✅ SSO: Token récupéré depuis deep link mobile');
          }
          
          return token;
        }
      }
      
      // Vérifier si un token est déjà stocké
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString(_ssoTokenKey);
      final storedSource = prefs.getString(_ssoSourceKey);
      
      if (storedToken != null && storedSource == 'sika') {
        final storedTimestamp = prefs.getString(_ssoTimestampKey);
        if (storedTimestamp != null) {
          final tokenTime = int.tryParse(storedTimestamp) ?? 0;
          final now = DateTime.now().millisecondsSinceEpoch;
          final diff = now - tokenTime;
          
          if (diff > 5 * 60 * 1000) {
            if (kDebugMode) {
              print('⚠️ SSO: Token stocké trop ancien');
            }
            await clearSSOToken();
            return null;
          }
        }
        
        return storedToken;
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ SSO: Erreur lors de la récupération du token: $e');
      }
      return null;
    }
  }

  /// Valider le token SSO auprès de l'API Sika
  Future<Map<String, dynamic>?> validateSSOToken(String token) async {
    try {
      final response = await _dio.post(
        '/auth/validate-token',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      
      if (response.statusCode == 200 && response.data['valid'] == true) {
        return {
          'valid': true,
          'user_id': response.data['user_id'],
          'user': response.data['user'],
          'token': token,
        };
      }
      
      return null;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ SSO: Erreur de validation: ${e.response?.statusCode} - ${e.message}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ SSO: Erreur inattendue: $e');
      }
      return null;
    }
  }

  /// Clés partagées avec SwaAuthService / ApiService pour une session unifiée
  static const String _unifiedTokenKey = 'auth_token';
  static const String _unifiedUserDataKey = 'user_data';

  /// Connecter automatiquement l'utilisateur via SSO et unifier la session
  /// (écrit aussi dans auth_token / user_data pour que ApiService et AuthNotifier voient la même session)
  Future<bool> autoLoginViaSSO({
    String? initialUrl,
    Map<String, dynamic>? arguments,
  }) async {
    try {
      final token = await getSSOTokenFromDeepLink(
        initialUrl: initialUrl,
        arguments: arguments,
      );
      
      if (token == null) {
        if (kDebugMode) {
          print('ℹ️ SSO: Aucun token SSO trouvé');
        }
        return false;
      }
      
      final validation = await validateSSOToken(token);
      
      if (validation == null || !validation['valid']) {
        if (kDebugMode) {
          print('❌ SSO: Token invalide');
        }
        await clearSSOToken();
        return false;
      }
      
      final userJson = validation['user'] as Map<String, dynamic>;
      final adaptedUserJson = _adaptUserJson(userJson);
      final user = SikaUser.fromJson(adaptedUserJson);
      
      // Vérifier si l'utilisateur a accès à SWA
      if (!user.hasSwaAccess) {
        if (kDebugMode) {
          print('❌ SSO: Utilisateur sans accès SWA');
        }
        await clearSSOToken();
        return false;
      }
      
      final refresh = (arguments?['refresh_token'] as String?)?.trim() ??
          Uri.tryParse(initialUrl ?? '')?.queryParameters['refresh_token']?.trim() ??
          '';
      await AuthTokenCoordinator.persistTokens(
        accessToken: token,
        refreshToken: refresh.isNotEmpty ? refresh : null,
      );
      final secure = TokenStorage();
      await secure.writeAccessToken(token);
      if (refresh.isNotEmpty) {
        await secure.writeRefreshToken(refresh);
      }
      final userJsonUnified = json.encode(_toUserFormat(userJson));
      await secure.writeUserJson(userJsonUnified);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userDataKey, json.encode(user.toJson()));
      
      if (kDebugMode) {
        print('✅ SSO: Connexion automatique réussie pour ${user.name}');
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ SSO: Erreur lors de la connexion automatique: $e');
      }
      return false;
    }
  }

  /// Format User (auth_models) pour partager la session avec SwaAuthService
  Map<String, dynamic> _toUserFormat(Map<String, dynamic> apiUser) {
    final createdAt = apiUser['created_at'] ?? apiUser['createdAt'];
    final updatedAt = apiUser['updated_at'] ?? apiUser['updatedAt'];
    return {
      'id': apiUser['id']?.toString() ?? '',
      'name': apiUser['name'] ?? '',
      'email': apiUser['email'] ?? '',
      'phone': apiUser['phone'],
      'avatar': apiUser['avatar'],
      'email_verified': apiUser['email_verified'] ?? true,
      'created_at': createdAt is String ? createdAt : createdAt?.toString(),
      'updated_at': updatedAt is String ? updatedAt : updatedAt?.toString(),
    };
  }

  /// Adapter le format JSON utilisateur depuis l'API
  Map<String, dynamic> _adaptUserJson(Map<String, dynamic> userJson) {
    return {
      'id': userJson['id'] ?? '',
      'name': userJson['name'] ?? '',
      'email': userJson['email'] ?? '',
      'phone': userJson['phone'],
      'avatar': userJson['avatar'],
      'spaces': List<String>.from(userJson['spaces'] ?? []),
      'role': userJson['auth_level'] ?? userJson['role'] ?? 'user',
      'isOnline': userJson['isOnline'] ?? false,
      'lastSeen': userJson['lastSeen'] ?? DateTime.now().toIso8601String(),
      'createdAt': userJson['created_at'] ?? userJson['createdAt'] ?? DateTime.now().toIso8601String(),
      'preferences': userJson['preferences'] ?? {},
      'swaProfile': userJson['swaProfile'] ?? {},
    };
  }

  /// Récupérer l'utilisateur actuellement connecté
  Future<SikaUser?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userDataKey);
      
      if (userData != null) {
        final userJson = json.decode(userData) as Map<String, dynamic>;
        return SikaUser.fromJson(userJson);
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération de l\'utilisateur: $e');
      }
      return null;
    }
  }

  /// Récupérer le token d'authentification actuel
  Future<String?> getCurrentToken() async {
    try {
      return AuthTokenCoordinator.readAccessToken();
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération du token: $e');
      }
      return null;
    }
  }

  /// Vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await getCurrentToken();
    final user = await getCurrentUser();
    return token != null && user != null;
  }

  /// Effacer le token SSO et les données utilisateur (session unifiée incluse)
  Future<void> clearSSOToken() async {
    try {
      await AuthTokenCoordinator.clearSession();
      final prefs = await SharedPreferences.getInstance();
      final secure = TokenStorage();
      await prefs.remove(_ssoTokenKey);
      await prefs.remove(_ssoSourceKey);
      await prefs.remove(_ssoTimestampKey);
      await prefs.remove(_userDataKey);
      await secure.clearAll();
      
      if (kDebugMode) {
        print('✅ SSO: Token et données effacés');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de l\'effacement du token SSO: $e');
      }
    }
  }

  /// Déconnexion complète
  Future<void> logout() async {
    await clearSSOToken();
  }
}
