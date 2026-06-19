// Service d'authentification pour SWA
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_models.dart';
import '../services/api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiService _apiService = ApiService();
  User? _currentUser;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // Initialiser le service
  Future<void> initialize() async {
    await _loadCurrentUser();
  }

  // Charger l'utilisateur actuel depuis le stockage local
  Future<void> _loadCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      
      if (userJson != null) {
        final userMap = Map<String, dynamic>.from(
          const JsonDecoder().convert(userJson)
        );
        _currentUser = User.fromJson(userMap);
      }
    } catch (e) {
      // Erreur silencieuse - utilisateur non connecté
    }
  }

  // Note: L'inscription se fait uniquement sur l'application SIKA
  // Les applications satellites ne gèrent que la connexion
  
  /// Inscription - DÉSACTIVÉE (utilise SIKA)
  /// 
  /// L'inscription se fait uniquement sur l'application SIKA principale.
  /// Cette méthode ne doit pas être utilisée.
  @Deprecated('L\'inscription se fait uniquement sur SIKA')
  Future<AuthResponse> register(UserCreate userData) async {
    throw UnimplementedError(
      'L\'inscription se fait uniquement sur l\'application SIKA principale. '
      'Veuillez vous inscrire sur https://sika.ci ou via l\'application SIKA.'
    );
  }

  // Connexion
  Future<TokenResponse> login(UserLogin loginData) async {
    try {
      final response = await _apiService.post('/auth/login', data: loginData.toJson());
      
      if (response.statusCode == 200) {
        final tokenResponse = TokenResponse.fromJson(response.data);
        
        // Sauvegarder les données utilisateur
        _currentUser = tokenResponse.user;
        await _saveUser(_currentUser!);
        await _saveToken(tokenResponse.accessToken);
        
        return tokenResponse;
      } else {
        throw Exception(response.data['detail'] ?? 'Erreur de connexion');
      }
    } catch (e) {
      throw Exception('Erreur connexion: ${e.toString()}');
    }
  }

  // Vérifier si l'utilisateur est connecté
  Future<bool> checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) return false;
      
      // Vérifier le token avec l'API
      final response = await _apiService.get('/auth/me');
      
      if (response.statusCode == 200) {
        _currentUser = User.fromJson(response.data);
        await _saveUser(_currentUser!);
        return true;
      } else {
        await logout();
        return false;
      }
    } catch (e) {
      await logout();
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token != null) {
        await _apiService.post('/auth/logout');
      }
    } catch (e) {
      // Erreur silencieuse
    } finally {
      await _clearUser();
      await _clearToken();
      _currentUser = null;
    }
  }

  // Rafraîchir le token
  Future<bool> refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token');
      
      if (refreshToken == null) return false;
      
      final response = await _apiService.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });
      
      if (response.statusCode == 200) {
        final tokenResponse = TokenResponse.fromJson(response.data);
        await _saveToken(tokenResponse.accessToken);
        return true;
      } else {
        await logout();
        return false;
      }
    } catch (e) {
      await logout();
      return false;
    }
  }

  // Mettre à jour le profil
  Future<User> updateProfile(UserUpdate userData) async {
    try {
      final response = await _apiService.put('/auth/me', data: userData.toJson());
      
      if (response.statusCode == 200) {
        _currentUser = User.fromJson(response.data);
        await _saveUser(_currentUser!);
        return _currentUser!;
      } else {
        throw Exception(response.data['detail'] ?? 'Erreur de mise à jour');
      }
    } catch (e) {
      throw Exception('Erreur mise à jour profil: ${e.toString()}');
    }
  }

  // Sauvegarder l'utilisateur
  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  // Sauvegarder le token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Nettoyer les données utilisateur
  Future<void> _clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
  }

  // Nettoyer le token
  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
  }
}
