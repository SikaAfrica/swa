// 📁 core/services/swa_idjowle_service.dart
// Service SWA pour intégrer IDJOWLÊ (visites immobilières live)

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
// import '../../../sika/lib/core/services/idjowle_call_service.dart';
// import '../../../sika/lib/core/models/idjowle_models.dart';
import 'sika_sync_service.dart';

/// Stub pour IdjowleCallService (désactivé temporairement)
class IdjowleCallService {
  Future<dynamic> initiateCall({
    required String type,
    required List<String> participantIds,
    required Map<String, dynamic> metadata,
  }) async {
    throw UnimplementedError('IdjowleCallService not available in SWA satellite');
  }

  Future<void> joinCall(String callId, String userId) async {
    throw UnimplementedError('IdjowleCallService not available in SWA satellite');
  }

  Future<void> endCall(String callId, String userId) async {
    throw UnimplementedError('IdjowleCallService not available in SWA satellite');
  }

  Future<void> toggleVideo(String callId, String participantId, bool enabled) async {
    throw UnimplementedError('IdjowleCallService not available in SWA satellite');
  }

  Future<void> toggleAudio(String callId, String participantId, bool enabled) async {
    throw UnimplementedError('IdjowleCallService not available in SWA satellite');
  }
}

/// Service pour les visites immobilières live via IDJOWLÊ
class SwaIdjowleService {
  final IdjowleCallService _idjowleService;
  final SikaSyncService _syncService;
  final Dio _dio;
  final Uuid _uuid = const Uuid();

  SwaIdjowleService({
    required IdjowleCallService idjowleService,
    required SikaSyncService syncService,
    required Dio dio,
  })  : _idjowleService = idjowleService,
        _syncService = syncService,
        _dio = dio;

  /// Démarrer une visite immobilière live
  Future<SwaVisitSession> startPropertyVisit({
    required String propertyId,
    required String agentId,
    required String clientId,
    String? scheduledDate,
  }) async {
    try {
      // 1. Créer une conversation contextuelle pour la propriété
      final conversationId = await _createPropertyConversation(
        propertyId: propertyId,
        agentId: agentId,
        clientId: clientId,
      );

      // 2. Démarrer l'appel vidéo via IDJOWLÊ
      final callSession = await _idjowleService.initiateCall(
        type: 'video',
        participantIds: [agentId, clientId],
        metadata: {
          'propertyId': propertyId,
          'conversationId': conversationId,
          'visitType': 'property_tour',
          'space': 'swa',
        },
      );

      // 3. Générer un code de visite unique
      final visitCode = 'SWA_${propertyId.substring(0, 8)}_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

      // 4. Créer la session SWA
      final swaSession = SwaVisitSession(
        callId: callSession.id,
        visitCode: visitCode,
        conversationId: conversationId,
        propertyId: propertyId,
        agentId: agentId,
        clientId: clientId,
        status: SwaVisitStatus.initiating,
        startedAt: DateTime.now(),
        joinUrl: '/idjowle/calls/${callSession.id}/join',
      );

      // 5. Synchroniser avec le backend SWA
      await _syncVisitWithBackend(swaSession);

      print('✅ Visite live créée: $visitCode - Call: ${callSession.id}');
      return swaSession;

    } catch (e) {
      print('❌ Erreur création visite live: $e');
      rethrow;
    }
  }

  /// Rejoindre une visite existante
  Future<SwaVisitSession> joinPropertyVisit({
    required String visitCode,
    required String userId,
  }) async {
    try {
      // 1. Récupérer les détails de la visite depuis le backend
      final response = await _dio.get('/swa/idjowle/visits/codes/$visitCode');
      
      if (response.statusCode != 200) {
        throw Exception('Code de visite invalide');
      }

      final data = response.data['visit'];
      final callId = data['call_id'];

      // 2. Rejoindre l'appel IDJOWLÊ
      await _idjowleService.joinCall(callId, userId);

      // 3. Créer la session SWA
      final swaSession = SwaVisitSession(
        callId: callId,
        visitCode: visitCode,
        conversationId: data['conversation_id'] ?? '',
        propertyId: data['property']['id'],
        agentId: data['participants']['agent_id'],
        clientId: data['participants']['client_id'],
        status: SwaVisitStatus.active,
        startedAt: DateTime.parse(data['started_at']),
        joinUrl: data['join_url'],
        property: SwaPropertyInfo.fromMap(data['property']),
      );

      print('✅ Rejoint la visite: $visitCode');
      return swaSession;

    } catch (e) {
      print('❌ Erreur rejoindre visite: $e');
      rethrow;
    }
  }

  /// Terminer une visite
  Future<void> endPropertyVisit({
    required String callId,
    required String userId,
  }) async {
    try {
      // 1. Terminer l'appel IDJOWLÊ
      await _idjowleService.endCall(callId, userId);

      // 2. Notifier le backend SWA
      await _dio.post('/swa/idjowle/visits/$callId/end');

      print('✅ Visite terminée: $callId');

    } catch (e) {
      print('❌ Erreur terminaison visite: $e');
      rethrow;
    }
  }

  /// Récupérer les visites actives de l'utilisateur
  Future<List<SwaVisitSession>> getActiveVisits(String userId) async {
    try {
      final response = await _dio.get('/swa/idjowle/visits/active');
      
      if (response.statusCode != 200) {
        return [];
      }

      final List<dynamic> visitsData = response.data['active_visits'];
      
      return visitsData.map((visitData) {
        return SwaVisitSession(
          callId: visitData['call_id'],
          visitCode: visitData['visit_code'],
          conversationId: '', // Désactivé pour l'instant
          propertyId: visitData['property']['id'],
          agentId: visitData['is_agent'] ? userId : visitData['property']['agent_id'] ?? '',
          clientId: visitData['is_client'] ? userId : visitData['property']['client_id'] ?? '',
          status: _mapCallStatus(visitData['status']),
          startedAt: DateTime.parse(visitData['started_at']),
          joinUrl: '/idjowle/calls/${visitData['call_id']}/join',
          property: SwaPropertyInfo.fromMap(visitData['property']),
        );
      }).toList();

    } catch (e) {
      print('❌ Erreur récupération visites actives: $e');
      return [];
    }
  }

  /// Vérifier si une propriété a une visite en cours
  Future<bool> hasActiveVisit(String propertyId) async {
    try {
      final response = await _dio.get('/swa/idjowle/properties/$propertyId/visit-status');
      
      if (response.statusCode != 200) {
        return false;
      }

      return response.data['has_active_visit'] ?? false;

    } catch (e) {
      print('❌ Erreur vérification visite active: $e');
      return false;
    }
  }

  /// Créer une conversation contextuelle pour la propriété
  Future<String> _createPropertyConversation({
    required String propertyId,
    required String agentId,
    required String clientId,
  }) async {
    try {
      final conversationData = {
        'name': 'Visite Propriété #$propertyId',
        'description': 'Conversation pour visite immobilière live',
        'participantIds': [agentId, clientId],
        'type': 'direct',
        'isGroup': false,
        'space': 'swa',
        'context': {
          'propertyId': propertyId,
          'conversationType': 'property_visit',
        },
        'createdAt': DateTime.now().toIso8601String(),
      };

      final response = await _dio.post('/idjowle/conversations', data: conversationData);
      
      if (response.statusCode == 201) {
        return response.data['conversation']['id'];
      }

      // Fallback : générer un ID local
      return _uuid.v4();

    } catch (e) {
      print('⚠️ Erreur création conversation (fallback): $e');
      return _uuid.v4();
    }
  }

  /// Synchroniser la visite avec le backend SWA
  Future<void> _syncVisitWithBackend(SwaVisitSession session) async {
    try {
      final visitData = {
        'propertyId': session.propertyId,
        'agentId': session.agentId,
        'clientId': session.clientId,
        'callId': session.callId,
        'visitCode': session.visitCode,
        'status': session.status.name,
        'startedAt': session.startedAt.toIso8601String(),
      };

      await _dio.post('/swa/idjowle/visits/start', data: visitData);

    } catch (e) {
      print('⚠️ Erreur synchronisation backend: $e');
      // Ne pas bloquer le processus
    }
  }

  /// Activer/Désactiver la vidéo
  Future<void> toggleVideo(String callId, String participantId, bool enabled) async {
    try {
      await _idjowleService.toggleVideo(callId, participantId, enabled);
      print('✅ Vidéo ${enabled ? "activée" : "désactivée"} pour $participantId');
    } catch (e) {
      print('❌ Erreur toggle vidéo: $e');
      rethrow;
    }
  }

  /// Activer/Désactiver l'audio
  Future<void> toggleAudio(String callId, String participantId, bool enabled) async {
    try {
      await _idjowleService.toggleAudio(callId, participantId, enabled);
      print('✅ Audio ${enabled ? "activé" : "désactivé"} pour $participantId');
    } catch (e) {
      print('❌ Erreur toggle audio: $e');
      rethrow;
    }
  }

  /// Récupérer l'historique des visites
  Future<List<SwaVisitSession>> getVisitHistory(String userId, {int limit = 20}) async {
    try {
      final response = await _dio.get('/swa/idjowle/visits/history', queryParameters: {
        'limit': limit,
      });
      
      if (response.statusCode != 200) {
        return [];
      }

      final List<dynamic> visitsData = response.data['visits'] ?? [];
      
      return visitsData.map((visitData) {
        return SwaVisitSession(
          callId: visitData['call_id'],
          visitCode: visitData['visit_code'],
          conversationId: '', // Désactivé pour l'instant
          propertyId: visitData['property']['id'],
          agentId: visitData['agent_id'],
          clientId: visitData['client_id'],
          status: _mapCallStatus(visitData['status']),
          startedAt: DateTime.parse(visitData['started_at']),
          endedAt: visitData['ended_at'] != null ? DateTime.parse(visitData['ended_at']) : null,
          joinUrl: visitData['join_url'] ?? '',
          property: visitData['property'] != null ? SwaPropertyInfo.fromMap(visitData['property']) : null,
        );
      }).toList();

    } catch (e) {
      print('❌ Erreur récupération historique visites: $e');
      return [];
    }
  }

  /// Mapper le statut d'appel IDJOWLÊ vers le statut de visite SWA
  SwaVisitStatus _mapCallStatus(String callStatus) {
    switch (callStatus) {
      case 'ringing':
        return SwaVisitStatus.initiating;
      case 'ongoing':
      case 'accepted':
        return SwaVisitStatus.active;
      case 'ended':
        return SwaVisitStatus.completed;
      case 'missed':
      case 'rejected':
        return SwaVisitStatus.cancelled;
      default:
        return SwaVisitStatus.initiating;
    }
  }
}

/// Modèle pour une session de visite SWA
class SwaVisitSession {
  final String callId;
  final String visitCode;
  final String conversationId;
  final String propertyId;
  final String agentId;
  final String clientId;
  final SwaVisitStatus status;
  final DateTime startedAt;
  final String joinUrl;
  final SwaPropertyInfo? property;
  final DateTime? endedAt;

  SwaVisitSession({
    required this.callId,
    required this.visitCode,
    this.conversationId = '', // Optionnel pour l'instant
    required this.propertyId,
    required this.agentId,
    required this.clientId,
    required this.status,
    required this.startedAt,
    required this.joinUrl,
    this.property,
    this.endedAt,
  });

  SwaVisitSession copyWith({
    String? callId,
    String? visitCode,
    String? conversationId,
    String? propertyId,
    String? agentId,
    String? clientId,
    SwaVisitStatus? status,
    DateTime? startedAt,
    String? joinUrl,
    SwaPropertyInfo? property,
    DateTime? endedAt,
  }) {
    return SwaVisitSession(
      callId: callId ?? this.callId,
      visitCode: visitCode ?? this.visitCode,
      conversationId: conversationId ?? this.conversationId,
      propertyId: propertyId ?? this.propertyId,
      agentId: agentId ?? this.agentId,
      clientId: clientId ?? this.clientId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      joinUrl: joinUrl ?? this.joinUrl,
      property: property ?? this.property,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  bool get isActive => status == SwaVisitStatus.active;
  bool get isCompleted => status == SwaVisitStatus.completed;
  bool get isInitiating => status == SwaVisitStatus.initiating;
  bool get isCancelled => status == SwaVisitStatus.cancelled;
}

/// Statuts de visite SWA
enum SwaVisitStatus {
  initiating,
  active,
  completed,
  cancelled,
}

/// Informations sur une propriété pour la visite
class SwaPropertyInfo {
  final String id;
  final String title;
  final String address;
  final String type;
  final double price;

  SwaPropertyInfo({
    required this.id,
    required this.title,
    required this.address,
    required this.type,
    required this.price,
  });

  factory SwaPropertyInfo.fromMap(Map<String, dynamic> map) {
    return SwaPropertyInfo(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      address: map['address'] ?? '',
      type: map['type'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'type': type,
      'price': price,
    };
  }
}
