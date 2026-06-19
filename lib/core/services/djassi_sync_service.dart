// 📁 core/services/djassi_sync_service.dart
// Service pour synchroniser DJASSI avec SIKA dans l'app satellite SWA

import 'package:dio/dio.dart';
import 'sika_sync_service.dart';

/// Service pour synchroniser DJASSI avec SIKA
class DjassiSyncService {
  final SikaSyncService _syncService;
  final Dio _dio;

  DjassiSyncService({
    required SikaSyncService syncService,
    required Dio dio,
  })  : _syncService = syncService,
        _dio = dio;

  /// Récupérer les articles depuis SIKA
  Future<List<Map<String, dynamic>>> fetchArticles({
    DateTime? since,
    List<String>? categories,
    int? limit,
  }) async {
    try {
      final data = await _syncService.fetchDataFromSika(
        dataType: 'article',
        since: since,
      );

      if (categories != null && categories.isNotEmpty) {
        return data.where((article) {
          final articleCategories = article['categories'] as List<dynamic>?;
          if (articleCategories == null) return false;
          return categories.any((cat) => articleCategories.contains(cat));
        }).toList();
      }

      if (limit != null) {
        return data.take(limit).toList();
      }

      return data;
    } catch (e) {
      print('❌ Erreur récupération articles: $e');
      return [];
    }
  }

  /// Partager du contenu vers DJASSI (via SIKA)
  Future<String?> shareToDjassi({
    required String contentType,
    required String contentId,
    required Map<String, dynamic> contentData,
    String? customMessage,
  }) async {
    try {
      final shareData = {
        'fromApp': 'SWA',
        'contentType': contentType,
        'contentId': contentId,
        'contentData': contentData,
        'customMessage': customMessage,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final success = await _syncService.sendDataToSika(
        dataType: 'article_share',
        data: shareData,
        action: 'create',
      );

      if (success) {
        final id = shareData['id'] ?? shareData['_id'];
        return id?.toString();
      }

      return null;
    } catch (e) {
      print('❌ Erreur partage vers DJASSI: $e');
      return null;
    }
  }

  /// Partager une propriété vers DJASSI
  Future<String?> shareProperty({
    required String propertyId,
    required Map<String, dynamic> propertyData,
    String? message,
  }) async {
    return await shareToDjassi(
      contentType: 'property',
      contentId: propertyId,
      contentData: propertyData,
      customMessage: message,
    );
  }
}

