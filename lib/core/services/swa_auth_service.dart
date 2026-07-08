import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'api_service.dart';
import 'sika_sso_service.dart';
import 'token_storage.dart';
import 'auth_token_coordinator.dart';
import '../models/auth_models.dart';

final swaAuthServiceProvider = Provider<SwaAuthService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SwaAuthService(apiService);
});

class SwaAuthService {
  final ApiService _apiService;
  final TokenStorage _tokenStorage = TokenStorage();

  SwaAuthService(this._apiService);

  // Connexion (compatible sikapi : email_or_phone_or_username, access_token, refresh_token, user)
  Future<TokenResponse> login(UserLogin loginData) async {
    try {
      print('SWA Auth: Tentative de connexion pour ${loginData.email}');
      
      final response = await _apiService.post('/auth/login', data: loginData.toJson());
      
      if (response.statusCode == 200) {
        final data = response.data is Map ? response.data as Map<String, dynamic> : <String, dynamic>{};
        final tokenResponse = TokenResponse.fromJson(data);
        await _saveTokens(tokenResponse.accessToken, tokenResponse.refreshToken);
        await _apiService.setAuthToken(
          tokenResponse.accessToken,
          refreshToken: tokenResponse.refreshToken,
        );
        
        // Utiliser l'utilisateur retourné par le login sikapi si présent
        if (data['user'] != null) {
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          await _saveUser(user);
        } else {
          // Sinon récupérer via /auth/me
          final userResponse = await _apiService.get('/auth/me');
          if (userResponse.statusCode == 200) {
            final meData = userResponse.data is Map ? userResponse.data as Map<String, dynamic> : <String, dynamic>{};
            final userObj = meData['user'];
            if (userObj != null) {
              final user = User.fromJson(userObj as Map<String, dynamic>);
              await _saveUser(user);
            }
          }
        }
        
        print('SWA Auth: Connexion réussie');
        return tokenResponse;
      } else {
        throw Exception('Erreur de connexion: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('SWA Auth: Erreur de connexion: $e');
      final detail = e.response?.data is Map ? (e.response!.data as Map)['detail'] : null;
      final message = detail is String ? detail : (e.message ?? 'Échec de la connexion');
      throw Exception(message);
    } catch (e) {
      print('SWA Auth: Erreur de connexion: $e');
      throw Exception(e is Exception ? e.toString() : 'Échec de la connexion');
    }
  }

  // Déconnexion (session unifiée : efface aussi les clés SSO)
  Future<void> logout() async {
    try {
      print('SWA Auth: Déconnexion en cours');
      
      try {
        await _apiService.post('/auth/logout');
      } catch (e) {
        print('SWA Auth: Erreur lors de la déconnexion API: $e');
      }
      
      await _clearTokens();
      await _clearUser();
      _apiService.clearAuthToken();
      await SikaSSOService().clearSSOToken();
      
      print('SWA Auth: Déconnexion réussie');
    } catch (e) {
      print('SWA Auth: Erreur lors de la déconnexion: $e');
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  // Rafraîchir le token
  Future<TokenResponse> refreshToken(String refreshToken) async {
    try {
      print('SWA Auth: Rafraîchissement du token');
      
      final response = await _apiService.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });
      
      if (response.statusCode == 200) {
        final tokenResponse = TokenResponse.fromJson(response.data);
        await _saveTokens(tokenResponse.accessToken, tokenResponse.refreshToken);
        await _apiService.setAuthToken(
          tokenResponse.accessToken,
          refreshToken: tokenResponse.refreshToken,
        );
        
        print('SWA Auth: Token rafraîchi avec succès');
        return tokenResponse;
      } else {
        throw Exception('Erreur de rafraîchissement du token');
      }
    } catch (e) {
      print('SWA Auth: Erreur lors du rafraîchissement: $e');
      throw Exception('Échec du rafraîchissement du token: $e');
    }
  }

  // Obtenir le profil utilisateur
  Future<User> getProfile() async {
    try {
      print('SWA Auth: Récupération du profil utilisateur');
      
      final response = await _apiService.get('/auth/me');
      
      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUser(user);
        
        print('SWA Auth: Profil récupéré avec succès');
        return user;
      } else {
        throw Exception('Erreur lors de la récupération du profil');
      }
    } catch (e) {
      print('SWA Auth: Erreur lors de la récupération du profil: $e');
      throw Exception('Échec de la récupération du profil: $e');
    }
  }

  // Mettre à jour le profil
  Future<User> updateProfile(UserUpdate updateData) async {
    try {
      print('SWA Auth: Mise à jour du profil utilisateur');
      
      final response = await _apiService.put('/auth/profile', data: updateData.toJson());
      
      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUser(user);
        
        print('SWA Auth: Profil mis à jour avec succès');
        return user;
      } else {
        throw Exception('Erreur lors de la mise à jour du profil');
      }
    } catch (e) {
      print('SWA Auth: Erreur lors de la mise à jour: $e');
      throw Exception('Échec de la mise à jour du profil: $e');
    }
  }

  // Vérifier l'email
  Future<void> verifyEmail(String token) async {
    try {
      print('SWA Auth: Vérification de l\'email');
      
      final response = await _apiService.post('/auth/verify-email', data: {
        'token': token,
      });
      
      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la vérification de l\'email');
      }
      
      print('SWA Auth: Email vérifié avec succès');
    } catch (e) {
      print('SWA Auth: Erreur lors de la vérification: $e');
      throw Exception('Échec de la vérification de l\'email: $e');
    }
  }

  // Demander la réinitialisation du mot de passe
  Future<void> requestPasswordReset(String email) async {
    try {
      print('SWA Auth: Demande de réinitialisation du mot de passe');
      
      final response = await _apiService.post('/auth/forgot-password', data: {
        'email': email,
      });
      
      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la demande de réinitialisation');
      }
      
      print('SWA Auth: Demande de réinitialisation envoyée');
    } catch (e) {
      print('SWA Auth: Erreur lors de la demande: $e');
      throw Exception('Échec de la demande de réinitialisation: $e');
    }
  }

  // Réinitialiser le mot de passe
  Future<void> resetPassword(String token, String newPassword) async {
    try {
      print('SWA Auth: Réinitialisation du mot de passe');
      
      final response = await _apiService.post('/auth/reset-password', data: {
        'token': token,
        'password': newPassword,
      });
      
      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la réinitialisation du mot de passe');
      }
      
      print('SWA Auth: Mot de passe réinitialisé avec succès');
    } catch (e) {
      print('SWA Auth: Erreur lors de la réinitialisation: $e');
      throw Exception('Échec de la réinitialisation du mot de passe: $e');
    }
  }

  // Vérifier si l'utilisateur est connecté (token présent et non expiré)
  Future<bool> isLoggedIn() async {
    try {
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('SWA Auth: Erreur lors de la vérification de connexion: $e');
      return false;
    }
  }

  // Obtenir l'utilisateur actuel
  Future<User?> getCurrentUser() async {
    try {
      final userJson = await _tokenStorage.readUserJson();
      
      if (userJson != null) {
        final userData = json.decode(userJson);
        return User.fromJson(userData);
      }
      
      return null;
    } catch (e) {
      print('SWA Auth: Erreur lors de la récupération de l\'utilisateur: $e');
      return null;
    }
  }

  // Obtenir le token d'accès
  Future<String?> getAccessToken() async {
    try {
      return _tokenStorage.readAccessToken();
    } catch (e) {
      print('SWA Auth: Erreur lors de la récupération du token: $e');
      return null;
    }
  }

  // Obtenir le token de rafraîchissement
  Future<String?> getRefreshToken() async {
    try {
      return _tokenStorage.readRefreshToken();
    } catch (e) {
      print('SWA Auth: Erreur lors de la récupération du refresh token: $e');
      return null;
    }
  }

  // Initialiser l'authentification
  Future<void> initializeAuth() async {
    try {
      print('SWA Auth: Initialisation de l\'authentification');

      await _tokenStorage.migrateFromSharedPreferencesIfNeeded();
      
      final token = await getAccessToken();
      final refresh = await getRefreshToken();
      if (token != null) {
        await _apiService.setAuthToken(
          token,
          refreshToken: refresh,
        );
        print('SWA Auth: Token restauré');
      }
      
      print('SWA Auth: Initialisation terminée');
    } catch (e) {
      print('SWA Auth: Erreur lors de l\'initialisation: $e');
    }
  }

  // Sauvegarder les tokens
  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await _tokenStorage.writeAccessToken(accessToken);
    await _tokenStorage.writeRefreshToken(refreshToken);
  }

  // Sauvegarder l'utilisateur
  Future<void> _saveUser(User user) async {
    await _tokenStorage.writeUserJson(json.encode(user.toJson()));
  }

  // Effacer les tokens
  Future<void> _clearTokens() async {
    await _tokenStorage.clearAll();
  }

  // Effacer l'utilisateur
  Future<void> _clearUser() async {
    await _tokenStorage.writeUserJson('');
  }
}
