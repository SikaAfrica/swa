// Service d'intégration avec l'authentification SIKA centralisée pour SWA
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sika_user_model.dart';
import 'auth_token_coordinator.dart';
import 'sika_sso_service.dart';

class SikaAuthIntegration {
  static final SikaAuthIntegration _instance = SikaAuthIntegration._internal();
  factory SikaAuthIntegration() => _instance;
  SikaAuthIntegration._internal();

  late Dio _dio;
  String? _sikaBaseUrl;
  String? _currentToken;
  SikaUser? _currentUser;
  bool _isInitialized = false;

  // Configuration
  void initialize({String? sikaBaseUrl}) {
    _sikaBaseUrl = sikaBaseUrl ?? 'https://api.sika.ci';
    _isInitialized = true;
    
    _dio = Dio(BaseOptions(
      baseUrl: _sikaBaseUrl!,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'X-App-Name': 'swa',
        'X-App-Version': '1.0.0',
      },
    ));

    // Intercepteur pour la gestion des erreurs
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        print('Sika Auth Error: ${error.message}');
        if (error.response?.statusCode == 401) {
          // Token expiré, déconnecter l'utilisateur
          _clearAuthData();
        }
        handler.next(error);
      },
    ));
  }

  // === AUTHENTIFICATION ===

  /// Vérifier si l'utilisateur est connecté via SIKA
  Future<bool> isUserAuthenticated() async {
    try {
      final token = await AuthTokenCoordinator.readAccessToken();
      if (token == null || token.isEmpty) return false;
      
      // Vérifier la validité du token
      final isValid = await validateSikaToken(token);
      if (isValid) {
        _currentToken = token;
        await _loadUserData();
        return true;
      } else {
        await _clearAuthData();
        return false;
      }
    } catch (e) {
      print('Error checking authentication: $e');
      return false;
    }
  }

  /// Valider un token SIKA
  Future<bool> validateSikaToken(String token) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/validate-token',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final data = response.data;
      if (data == null || data is! Map) return false;
      return response.statusCode == 200 &&
          (data['valid'] == true || data['valid'] == 'true');
    } catch (e) {
      print('Token validation error: $e');
      return false;
    }
  }

  /// Charger les données utilisateur depuis le cache
  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('sika_user_data');
      
      if (userData != null) {
        final userJson = json.decode(userData);
        _currentUser = SikaUser.fromJson(userJson);
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  /// Sauvegarder les données utilisateur
  Future<void> _saveUserData(SikaUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sika_user_data', json.encode(user.toJson()));
      _currentUser = user;
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  /// Sauvegarder le token d'authentification
  Future<void> _saveAuthToken(String token, {String? refreshToken}) async {
    try {
      await AuthTokenCoordinator.persistTokens(
        accessToken: token,
        refreshToken: refreshToken,
      );
      _currentToken = token;
    } catch (e) {
      print('Error saving auth token: $e');
    }
  }

  /// Connexion via SIKA
  /// 
  /// Note: L'inscription se fait uniquement sur l'application SIKA
  /// Les applications satellites ne gèrent que la connexion
  Future<SikaUser?> loginViaSika(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'username': email, // Utiliser 'username' au lieu de 'email' pour compatibilité
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['access_token'] as String;
        final userJson = data['user'] as Map<String, dynamic>;
        
        final user = SikaUser.fromJson(userJson);
        
        // Vérifier si l'utilisateur a accès à SWA
        // L'utilisateur doit avoir l'espace 'swa' dans son profil
        if (!user.hasSwaAccess) {
          throw Exception('Accès non autorisé à SWA. Veuillez contacter le support SIKA pour activer l\'accès.');
        }
        
        await _saveAuthToken(token);
        await _saveUserData(user);
        
        return user;
      }
    } catch (e) {
      print('Login error: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
    return null;
  }

  /// Rafraîchir les données utilisateur
  Future<SikaUser?> refreshUserData() async {
    try {
      if (_currentToken == null) return null;
      
      final response = await _dio.get(
        '/auth/profile',
        options: Options(
          headers: {'Authorization': 'Bearer $_currentToken'},
        ),
      );
      
      if (response.statusCode == 200) {
        final user = SikaUser.fromJson(response.data);
        await _saveUserData(user);
        return user;
      }
    } catch (e) {
      print('Error refreshing user data: $e');
    }
    return null;
  }

  /// Déconnexion
  Future<void> logout() async {
    try {
      if (_currentToken != null) {
        await _dio.post(
          '/auth/logout',
          options: Options(
            headers: {'Authorization': 'Bearer $_currentToken'},
          ),
        );
      }
    } catch (e) {
      print('Logout error: $e');
    } finally {
      await _clearAuthData();
    }
  }

  /// Effacer toutes les données d'authentification
  Future<void> _clearAuthData() async {
    try {
      await SikaSSOService().clearSSOToken();
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('sika_user_data');
      _currentToken = null;
      _currentUser = null;
    } catch (e) {
      print('Error clearing auth data: $e');
    }
  }

  /// Vérifier les permissions SWA de l'utilisateur
  Future<bool> hasSwaPermission(String permission) async {
    try {
      if (_currentUser == null) return false;
      
      // Vérifier si l'utilisateur a accès à l'espace SWA
      return _currentUser!.spaces.contains('swa');
    } catch (e) {
      print('Error checking SWA permission: $e');
      return false;
    }
  }

  /// Récupérer l'utilisateur actuel
  SikaUser? get currentUser => _currentUser;

  /// Récupérer le token actuel
  String? get currentToken => _currentToken;

  /// Vérifier si l'utilisateur est connecté
  bool get isAuthenticated => _currentToken != null && _currentUser != null;

  /// Récupérer l'instance Dio pour les requêtes personnalisées
  Dio get dio {
    if (!_isInitialized) {
      initialize();
    }
    return _dio;
  }

  // === MÉTHODES COMPATIBILITÉ ===

  /// Récupérer le token d'authentification (alias pour currentToken)
  String? getAuthToken() => _currentToken;

  /// Sauvegarder le token d'authentification (alias pour _saveAuthToken)
  Future<void> saveAuthToken(String token) => _saveAuthToken(token);

  /// Récupérer les données utilisateur SIKA (alias pour currentUser)
  SikaUser? getSikaUserData(String? token) => _currentUser;

  /// Synchroniser les données utilisateur
  Future<void> syncUserData(String userId) async {
    // Implémentation de la synchronisation des données utilisateur
    try {
      if (_currentToken != null) {
        await refreshUserData();
      }
    } catch (e) {
      print('Error syncing user data: $e');
    }
  }

  /// Déconnexion depuis SIKA (alias pour logout)
  Future<void> logoutFromSika() => logout();
}
