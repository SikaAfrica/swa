import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/services/swa_api_service.dart';
import '../../../../core/services/token_service.dart';

/// Source de données distante pour les conversations SWA
class SwaChatRemoteDataSource {
  final SwaApiService _apiService;
  final TokenService _tokenService;
  final Logger _logger = Logger();

  SwaChatRemoteDataSource({
    required SwaApiService apiService,
    required TokenService tokenService,
  })  : _apiService = apiService,
        _tokenService = tokenService;

  /// Créer une conversation pour une propriété
  Future<Map<String, dynamic>> createPropertyConversation({
    required String propertyId,
    required String agentId,
    String? clientId,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/properties/$propertyId/conversation',
        data: {
          'agent_id': agentId,
          if (clientId != null) 'client_id': clientId,
          'type': 'swa_property',
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur création conversation propriété: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createPropertyConversation: $e');
      rethrow;
    }
  }

  /// Créer une conversation pour une visite
  Future<Map<String, dynamic>> createVisitConversation({
    required String visitId,
    required String agentId,
    required String clientId,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/visits/$visitId/conversation',
        data: {
          'agent_id': agentId,
          'client_id': clientId,
          'type': 'swa_visit',
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur création conversation visite: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createVisitConversation: $e');
      rethrow;
    }
  }

  /// Créer une conversation avec un agent
  Future<Map<String, dynamic>> createAgentConversation({
    required String agentId,
    String? clientId,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/agents/$agentId/conversation',
        data: {
          if (clientId != null) 'client_id': clientId,
          'type': 'swa_agent',
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur création conversation agent: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createAgentConversation: $e');
      rethrow;
    }
  }

  /// Envoyer un message dans une conversation
  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String content,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/conversations/$conversationId/messages',
        data: {
          'content': content,
          'message_type': messageType,
          if (mediaUrl != null) 'media_url': mediaUrl,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur envoi message: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API sendMessage: $e');
      rethrow;
    }
  }

  /// Récupérer les messages d'une conversation
  Future<Map<String, dynamic>> getConversationMessages(String conversationId) async {
    try {
      final response = await _apiService.get(
        '/swa/conversations/$conversationId/messages',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération messages: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getConversationMessages: $e');
      rethrow;
    }
  }

  /// Récupérer les conversations de l'utilisateur
  Future<Map<String, dynamic>> getUserConversations() async {
    try {
      final response = await _apiService.get(
        '/swa/conversations',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération conversations: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getUserConversations: $e');
      rethrow;
    }
  }

  /// Récupérer une conversation par son ID
  Future<Map<String, dynamic>> getConversation(String conversationId) async {
    try {
      final response = await _apiService.get(
        '/swa/conversations/$conversationId',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération conversation: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getConversation: $e');
      rethrow;
    }
  }

  /// Marquer une conversation comme lue
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      final response = await _apiService.post(
        '/swa/conversations/$conversationId/read',
      );
      
      if (response.statusCode != 200) {
        throw Exception('Erreur marquer conversation lue: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API markConversationAsRead: $e');
      rethrow;
    }
  }

  /// Supprimer une conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      final response = await _apiService.delete(
        '/swa/conversations/$conversationId',
      );
      
      if (response.statusCode != 200) {
        throw Exception('Erreur suppression conversation: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API deleteConversation: $e');
      rethrow;
    }
  }

  /// Démarrer un appel vidéo pour une visite
  Future<Map<String, dynamic>> startVisitCall({
    required String propertyId,
    required String agentId,
    String? clientId,
    DateTime? scheduledDate,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/idjowle/visits/start',
        data: {
          'property_id': propertyId,
          'agent_id': agentId,
          if (clientId != null) 'client_id': clientId,
          if (scheduledDate != null) 'scheduled_date': scheduledDate.toIso8601String(),
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur démarrage appel visite: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API startVisitCall: $e');
      rethrow;
    }
  }

  /// Terminer un appel vidéo
  Future<void> endVisitCall(String callId) async {
    try {
      final response = await _apiService.post(
        '/swa/idjowle/visits/$callId/end',
      );
      
      if (response.statusCode != 200) {
        throw Exception('Erreur terminaison appel visite: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API endVisitCall: $e');
      rethrow;
    }
  }

  /// Récupérer les appels actifs
  Future<Map<String, dynamic>> getActiveCalls() async {
    try {
      final response = await _apiService.get(
        '/swa/idjowle/visits/active',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération appels actifs: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getActiveCalls: $e');
      rethrow;
    }
  }
}
