import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/services/swa_api_service.dart';
import '../../../../core/services/token_service.dart';
import '../datasources/swa_chat_remote_datasource.dart';
import '../models/swa_conversation_model.dart';

/// Repository pour les conversations SWA avec IDJOWLÊ
class SwaChatRepository {
  final SwaChatRemoteDataSource _remoteDataSource;
  final Logger _logger = Logger();

  SwaChatRepository({
    required SwaChatRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  /// Créer une conversation pour une propriété
  Future<SwaConversation> createPropertyConversation({
    required String propertyId,
    required String agentId,
    String? clientId,
  }) async {
    try {
      _logger.i('Création conversation propriété: $propertyId');
      final conversationData = await _remoteDataSource.createPropertyConversation(
        propertyId: propertyId,
        agentId: agentId,
        clientId: clientId,
      );
      return SwaConversation.fromJson(conversationData);
    } catch (e) {
      _logger.e('Erreur création conversation propriété: $e');
      throw Exception('Impossible de créer la conversation: ${e.toString()}');
    }
  }

  /// Créer une conversation pour une visite
  Future<SwaConversation> createVisitConversation({
    required String visitId,
    required String agentId,
    required String clientId,
  }) async {
    try {
      _logger.i('Création conversation visite: $visitId');
      final conversationData = await _remoteDataSource.createVisitConversation(
        visitId: visitId,
        agentId: agentId,
        clientId: clientId,
      );
      return SwaConversation.fromJson(conversationData);
    } catch (e) {
      _logger.e('Erreur création conversation visite: $e');
      throw Exception('Impossible de créer la conversation: ${e.toString()}');
    }
  }

  /// Créer une conversation avec un agent
  Future<SwaConversation> createAgentConversation({
    required String agentId,
    String? clientId,
  }) async {
    try {
      _logger.i('Création conversation agent: $agentId');
      final conversationData = await _remoteDataSource.createAgentConversation(
        agentId: agentId,
        clientId: clientId,
      );
      return SwaConversation.fromJson(conversationData);
    } catch (e) {
      _logger.e('Erreur création conversation agent: $e');
      throw Exception('Impossible de créer la conversation: ${e.toString()}');
    }
  }

  /// Envoyer un message dans une conversation
  Future<SwaMessage> sendMessage({
    required String conversationId,
    required String content,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    try {
      _logger.i('Envoi message conversation: $conversationId');
      final messageData = await _remoteDataSource.sendMessage(
        conversationId: conversationId,
        content: content,
        messageType: messageType,
        mediaUrl: mediaUrl,
      );
      return SwaMessage.fromJson(messageData);
    } catch (e) {
      _logger.e('Erreur envoi message: $e');
      throw Exception('Impossible d\'envoyer le message: ${e.toString()}');
    }
  }

  /// Récupérer les messages d'une conversation
  Future<List<SwaMessage>> getConversationMessages(String conversationId) async {
    try {
      _logger.i('Récupération messages conversation: $conversationId');
      final messagesData = await _remoteDataSource.getConversationMessages(conversationId);
      return messagesData['messages']
          .map((data) => SwaMessage.fromJson(data))
          .toList();
    } catch (e) {
      _logger.e('Erreur récupération messages conversation: $e');
      throw Exception('Impossible de récupérer les messages: ${e.toString()}');
    }
  }

  /// Récupérer les conversations de l'utilisateur
  Future<List<SwaConversation>> getUserConversations() async {
    try {
      _logger.i('Récupération conversations utilisateur');
      final conversationsData = await _remoteDataSource.getUserConversations();
      return conversationsData['conversations']
          .map((data) => SwaConversation.fromJson(data))
          .toList();
    } catch (e) {
      _logger.e('Erreur récupération conversations utilisateur: $e');
      throw Exception('Impossible de récupérer les conversations: ${e.toString()}');
    }
  }

  /// Récupérer une conversation par son ID
  Future<SwaConversation> getConversation(String conversationId) async {
    try {
      _logger.i('Récupération conversation: $conversationId');
      final conversationData = await _remoteDataSource.getConversation(conversationId);
      return SwaConversation.fromJson(conversationData['conversation']);
    } catch (e) {
      _logger.e('Erreur récupération conversation: $e');
      throw Exception('Impossible de récupérer la conversation: ${e.toString()}');
    }
  }

  /// Marquer une conversation comme lue
  Future<void> markConversationAsRead(String conversationId) async {
    try {
      _logger.i('Marquer conversation lue: $conversationId');
      await _remoteDataSource.markConversationAsRead(conversationId);
    } catch (e) {
      _logger.e('Erreur marquer conversation lue: $e');
      throw Exception('Impossible de marquer la conversation comme lue: ${e.toString()}');
    }
  }

  /// Supprimer une conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      _logger.i('Suppression conversation: $conversationId');
      await _remoteDataSource.deleteConversation(conversationId);
    } catch (e) {
      _logger.e('Erreur suppression conversation: $e');
      throw Exception('Impossible de supprimer la conversation: ${e.toString()}');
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
      _logger.i('Démarrage appel visite: $propertyId');
      final callData = await _remoteDataSource.startVisitCall(
        propertyId: propertyId,
        agentId: agentId,
        clientId: clientId,
        scheduledDate: scheduledDate,
      );
      return callData;
    } catch (e) {
      _logger.e('Erreur démarrage appel visite: $e');
      throw Exception('Impossible de démarrer l\'appel: ${e.toString()}');
    }
  }

  /// Terminer un appel vidéo
  Future<void> endVisitCall(String callId) async {
    try {
      _logger.i('Terminaison appel visite: $callId');
      await _remoteDataSource.endVisitCall(callId);
    } catch (e) {
      _logger.e('Erreur terminaison appel visite: $e');
      throw Exception('Impossible de terminer l\'appel: ${e.toString()}');
    }
  }

  /// Récupérer les appels actifs
  Future<List<Map<String, dynamic>>> getActiveCalls() async {
    try {
      _logger.i('Récupération appels actifs');
      final callsData = await _remoteDataSource.getActiveCalls();
      return callsData['active_visits'] ?? [];
    } catch (e) {
      _logger.e('Erreur récupération appels actifs: $e');
      throw Exception('Impossible de récupérer les appels actifs: ${e.toString()}');
    }
  }

  /// Obtenir les types de conversations supportés
  List<String> getSupportedConversationTypes() {
    return [
      'swa_property',    // Conversation sur une propriété
      'swa_visit',       // Conversation pendant une visite
      'swa_agent',       // Conversation avec un agent
      'swa_support',     // Conversation support
    ];
  }

  /// Obtenir les types de messages supportés
  List<String> getSupportedMessageTypes() {
    return [
      'text',
      'image',
      'video',
      'audio',
      'file',
      'location',
      'contact',
    ];
  }
}
