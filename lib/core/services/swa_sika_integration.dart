// Service d'intégration SWA avec l'écosystème SIKA
import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/swa_config.dart';
import '../models/swa_models.dart';

class SwaSikaIntegration {
  static final SwaSikaIntegration _instance = SwaSikaIntegration._internal();
  factory SwaSikaIntegration() => _instance;
  SwaSikaIntegration._internal();

  late Dio _dio;
  bool _isInitialized = false;

  // === INITIALISATION ===

  Future<void> initialize({String? authToken}) async {
    if (_isInitialized) return;

    _dio = Dio(BaseOptions(
      baseUrl: SwaConfig.sikaBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'X-Space-ID': SwaConfig.sikaSpaceId,
        'X-Space-Name': SwaConfig.sikaSpaceName,
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      },
    ));

    // Intercepteur pour la gestion des erreurs
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        print('Sika Integration Error: ${error.message}');
        handler.next(error);
      },
    ));

    _isInitialized = true;
  }

  // === INTÉGRATION SIKA ===

  /// Récupérer la configuration de l'espace SIKA
  Future<Map<String, dynamic>> getSikaSpaceConfig() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/spaces/${SwaConfig.sikaSpaceId}');
      return response.data;
    } catch (e) {
      print('Error getting Sika space config: $e');
      return SwaConfig.getSikaSpaceConfig();
    }
  }

  /// Synchroniser les données avec SIKA
  Future<bool> syncWithSika() async {
    await _ensureInitialized();

    try {
      final response = await _dio.post('/sync', data: {
        'spaceId': SwaConfig.sikaSpaceId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return response.statusCode == 200;
    } catch (e) {
      print('Error syncing with Sika: $e');
      return false;
    }
  }

  /// Récupérer les notifications SIKA
  Future<List<Map<String, dynamic>>> getSikaNotifications() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/notifications', queryParameters: {
        'spaceId': SwaConfig.sikaSpaceId,
        'limit': 20,
      });

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting Sika notifications: $e');
      return [];
    }
  }

  /// Envoyer une notification à SIKA
  Future<bool> sendSikaNotification({
    required String title,
    required String message,
    String? type,
    Map<String, dynamic>? data,
  }) async {
    await _ensureInitialized();

    try {
      final response = await _dio.post('/notifications', data: {
        'spaceId': SwaConfig.sikaSpaceId,
        'title': title,
        'message': message,
        'type': type ?? 'info',
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending Sika notification: $e');
      return false;
    }
  }

  // === INTÉGRATION IDJOWLE ===

  /// Récupérer les conversations IDJOWLE
  Future<List<Map<String, dynamic>>> getIdjowleConversations() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('${SwaConfig.idjowleBaseUrl}/conversations', queryParameters: {
        'spaceId': SwaConfig.idjowleSpaceId,
        'limit': 50,
      });

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting IDJOWLE conversations: $e');
      return [];
    }
  }

  /// Envoyer un message IDJOWLE
  Future<bool> sendIdjowleMessage({
    required String conversationId,
    required String message,
    String? messageType,
  }) async {
    await _ensureInitialized();

    try {
      final response = await _dio.post('${SwaConfig.idjowleBaseUrl}/messages', data: {
        'conversationId': conversationId,
        'message': message,
        'messageType': messageType ?? 'text',
        'spaceId': SwaConfig.idjowleSpaceId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending IDJOWLE message: $e');
      return false;
    }
  }

  /// Créer une conversation IDJOWLE
  Future<String?> createIdjowleConversation({
    required String propertyId,
    required String agentId,
    String? initialMessage,
  }) async {
    await _ensureInitialized();

    try {
      final response = await _dio.post('${SwaConfig.idjowleBaseUrl}/conversations', data: {
        'spaceId': SwaConfig.idjowleSpaceId,
        'propertyId': propertyId,
        'agentId': agentId,
        'initialMessage': initialMessage,
        'timestamp': DateTime.now().toIso8601String(),
      });

      if (response.statusCode == 200) {
        return response.data['conversationId'];
      }
      return null;
    } catch (e) {
      print('Error creating IDJOWLE conversation: $e');
      return null;
    }
  }

  // === INTÉGRATION ANALYTICS ===

  /// Envoyer des analytics à SIKA
  Future<bool> sendAnalyticsToSika(Map<String, dynamic> analytics) async {
    await _ensureInitialized();

    try {
      final response = await _dio.post('/analytics', data: {
        'spaceId': SwaConfig.sikaSpaceId,
        'analytics': analytics,
        'timestamp': DateTime.now().toIso8601String(),
      });

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending analytics to Sika: $e');
      return false;
    }
  }

  /// Récupérer les analytics globales SIKA
  Future<Map<String, dynamic>?> getSikaAnalytics() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/analytics', queryParameters: {
        'spaceId': SwaConfig.sikaSpaceId,
        'period': '30d',
      });

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Error getting Sika analytics: $e');
      return null;
    }
  }

  // === INTÉGRATION ESPACES ===

  /// Récupérer la liste des espaces SIKA
  Future<List<Map<String, dynamic>>> getSikaSpaces() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/spaces');

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error getting Sika spaces: $e');
      return [];
    }
  }

  /// Récupérer les informations d'un espace SIKA
  Future<Map<String, dynamic>?> getSikaSpace(String spaceId) async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/spaces/$spaceId');

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Error getting Sika space: $e');
      return null;
    }
  }

  // === INTÉGRATION UTILISATEURS ===

  /// Récupérer le profil utilisateur SIKA
  Future<Map<String, dynamic>?> getSikaUserProfile() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/user/profile');

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Error getting Sika user profile: $e');
      return null;
    }
  }

  /// Mettre à jour le profil utilisateur SIKA
  Future<bool> updateSikaUserProfile(Map<String, dynamic> profile) async {
    await _ensureInitialized();

    try {
      final response = await _dio.put('/user/profile', data: profile);

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating Sika user profile: $e');
      return false;
    }
  }

  // === MÉTHODES UTILITAIRES ===

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  /// Mettre à jour le token d'authentification
  void updateAuthToken(String? token) {
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  /// Vérifier la connectivité SIKA
  Future<bool> checkSikaConnectivity() async {
    await _ensureInitialized();

    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      print('Sika connectivity check failed: $e');
      return false;
    }
  }

  /// Récupérer la configuration de l'application
  Map<String, dynamic> getAppConfig() {
    return SwaConfig.getAppConfig();
  }

  /// Récupérer la configuration de debug
  Map<String, dynamic> getDebugConfig() {
    return SwaConfig.getDebugConfig();
  }
}
