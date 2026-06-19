// 📁 core/services/idjowle_sync_service.dart
// Service pour synchroniser IDJOWLÊ avec SIKA dans l'app satellite SWA

import 'package:dio/dio.dart';
import 'sika_sync_service.dart';

/// Service pour synchroniser IDJOWLÊ avec SIKA
class IdjowleSyncService {
  final SikaSyncService _syncService;
  final Dio _dio;

  IdjowleSyncService({
    required SikaSyncService syncService,
    required Dio dio,
  })  : _syncService = syncService,
        _dio = dio;

  /// Récupérer les conversations depuis SIKA
  Future<List<Map<String, dynamic>>> fetchConversations({
    DateTime? since,
  }) async {
    try {
      final data = await _syncService.fetchDataFromSika(
        dataType: 'conversation',
        since: since,
      );
      return data;
    } catch (e) {
      print('❌ Erreur récupération conversations: $e');
      return [];
    }
  }

  /// Créer une conversation et synchroniser vers SIKA
  Future<String?> createConversation({
    required String title,
    required List<String> participants,
    String? contextId,
    String? contextType,
    Map<String, dynamic>? initialData,
  }) async {
    try {
      final conversationData = {
        'title': title,
        'participants': participants,
        'contextId': contextId,
        'contextType': contextType,
        'initialData': initialData ?? {},
        'space': 'swa',
        'createdAt': DateTime.now().toIso8601String(),
      };

      final success = await _syncService.sendDataToSika(
        dataType: 'conversation',
        data: conversationData,
        action: 'create',
      );

      if (success) {
        final id = conversationData['id'] ?? conversationData['_id'];
        return id?.toString();
      }

      return null;
    } catch (e) {
      print('❌ Erreur création conversation: $e');
      return null;
    }
  }

  /// Créer une conversation contextuelle pour une propriété
  Future<String?> createPropertyConversation({
    required String propertyId,
    required List<String> participants,
    Map<String, dynamic>? propertyData,
  }) async {
    return await createConversation(
      title: 'Propriété SWA #${propertyId.substring(0, 8)}',
      participants: participants,
      contextId: propertyId,
      contextType: 'property',
      initialData: {
        'propertyId': propertyId,
        ...?propertyData,
      },
    );
  }
}

