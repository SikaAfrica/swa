// Service de synchronisation des données utilisateur avec SIKA
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'sika_auth_integration.dart';
import '../models/sika_user_model.dart';

class UserDataSync {
  static final UserDataSync _instance = UserDataSync._internal();
  factory UserDataSync() => _instance;
  UserDataSync._internal();

  final SikaAuthIntegration _sikaAuth = SikaAuthIntegration();
  SikaUser? _cachedUser;
  DateTime? _lastSyncTime;

  // === SYNCHRONISATION ===

  /// Synchroniser les données utilisateur avec SIKA
  Future<SikaUser?> syncUserData({bool force = false}) async {
    try {
      // Vérifier si une synchronisation est nécessaire
      if (!force && _isSyncNeeded()) {
        return _cachedUser;
      }

      // Récupérer le token d'authentification
      final token = await _sikaAuth.getAuthToken();
      if (token == null) {
        print('No auth token available for sync');
        return null;
      }

      // Récupérer les données utilisateur depuis SIKA
      final user = await _sikaAuth.getSikaUserData(token);
      if (user == null) {
        print('Failed to fetch user data from SIKA');
        return _cachedUser;
      }

      // Sauvegarder les données mises à jour
      await _saveUserData(user);
      
      // Mettre à jour le cache
      _cachedUser = user;
      _lastSyncTime = DateTime.now();

      print('User data synced successfully');
      return user;
    } catch (e) {
      print('Error syncing user data: $e');
      return _cachedUser;
    }
  }

  /// Vérifier si une synchronisation est nécessaire
  bool _isSyncNeeded() {
    if (_cachedUser == null || _lastSyncTime == null) return true;
    
    // Synchroniser toutes les 5 minutes
    final timeSinceLastSync = DateTime.now().difference(_lastSyncTime!);
    return timeSinceLastSync.inMinutes >= 5;
  }

  /// Sauvegarder les données utilisateur localement
  Future<void> _saveUserData(SikaUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('swa_user_data', jsonEncode(user.toJson()));
      await prefs.setString('swa_last_sync', DateTime.now().toIso8601String());
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  /// Charger les données utilisateur depuis le cache local
  Future<SikaUser?> loadCachedUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('swa_user_data');
      final lastSyncString = prefs.getString('swa_last_sync');
      
      if (userDataString != null) {
        final userData = jsonDecode(userDataString);
        _cachedUser = SikaUser.fromJson(userData);
        
        if (lastSyncString != null) {
          _lastSyncTime = DateTime.parse(lastSyncString);
        }
        
        return _cachedUser;
      }
      return null;
    } catch (e) {
      print('Error loading cached user data: $e');
      return null;
    }
  }

  /// Mettre à jour les préférences utilisateur
  Future<bool> updateUserPreferences(Map<String, dynamic> preferences) async {
    try {
      if (_cachedUser == null) return false;

      // Mettre à jour les préférences localement
      final updatedUser = _cachedUser!.copyWith(
        preferences: {
          ..._cachedUser!.preferences,
          ...preferences,
        },
      );

      // Sauvegarder localement
      await _saveUserData(updatedUser);
      _cachedUser = updatedUser;

      // Synchroniser avec SIKA (en arrière-plan)
      _syncWithSika(updatedUser);

      return true;
    } catch (e) {
      print('Error updating user preferences: $e');
      return false;
    }
  }

  /// Mettre à jour le profil SWA de l'utilisateur
  Future<bool> updateSwaProfile(Map<String, dynamic> swaProfile) async {
    try {
      if (_cachedUser == null) return false;

      // Mettre à jour le profil SWA localement
      final updatedUser = _cachedUser!.copyWith(
        swaProfile: {
          ..._cachedUser!.swaProfile,
          ...swaProfile,
        },
      );

      // Sauvegarder localement
      await _saveUserData(updatedUser);
      _cachedUser = updatedUser;

      // Synchroniser avec SIKA (en arrière-plan)
      _syncWithSika(updatedUser);

      return true;
    } catch (e) {
      print('Error updating SWA profile: $e');
      return false;
    }
  }

  /// Synchroniser avec SIKA en arrière-plan
  void _syncWithSika(SikaUser user) {
    // Cette méthode peut être appelée de manière asynchrone
    // pour ne pas bloquer l'interface utilisateur
    Future.delayed(Duration.zero, () async {
      try {
        await _sikaAuth.syncUserData(user.id);
      } catch (e) {
        print('Background sync failed: $e');
      }
    });
  }

  /// Effacer toutes les données utilisateur
  Future<void> clearUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('swa_user_data');
      await prefs.remove('swa_last_sync');
      
      _cachedUser = null;
      _lastSyncTime = null;
    } catch (e) {
      print('Error clearing user data: $e');
    }
  }

  /// Vérifier si l'utilisateur a accès à SWA
  bool get hasSwaAccess {
    return _cachedUser?.hasSwaAccess ?? false;
  }

  /// Récupérer l'utilisateur actuel
  SikaUser? get currentUser => _cachedUser;

  /// Récupérer le temps de la dernière synchronisation
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Vérifier si les données sont à jour
  bool get isDataUpToDate {
    if (_lastSyncTime == null) return false;
    
    final timeSinceLastSync = DateTime.now().difference(_lastSyncTime!);
    return timeSinceLastSync.inMinutes < 5;
  }

  /// Forcer une synchronisation immédiate
  Future<SikaUser?> forceSync() async {
    return await syncUserData(force: true);
  }
}
