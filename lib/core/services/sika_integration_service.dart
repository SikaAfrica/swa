// import 'package:sika_storage/sika_storage.dart';
// import 'package:sika_api_client/sika_api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service d'intégration SIKA pour SWA
/// Ce service initialise et gère les packages SIKA unifiés
/// NOTE: Currently disabled - packages sika_storage and sika_api_client not yet implemented
class SikaIntegrationService {
  bool _isInitialized = false;

  /// Initialiser tous les services SIKA
  Future<void> initialize() async {
    if (_isInitialized) return;

    // TODO: Initialize when sika_storage and sika_api_client packages are available
    print('Sika Integration Service: Not yet implemented - packages missing');
    _isInitialized = true;
  }

  /// Vérifier si initialisé
  bool get isInitialized => _isInitialized;

  /// Nettoyer les ressources
  Future<void> dispose() async {
    _isInitialized = false;
  }

  // All methods are stubs until packages are implemented
  Future<void> storeSwaUserData({
    required String userId,
    required String name,
    required String email,
  }) async {
    throw UnimplementedError('sika_storage package not available');
  }

  Future<Map<String, String?>> getSwaUserData() async {
    throw UnimplementedError('sika_storage package not available');
  }

  Future<void> cacheProperties(List<Map<String, dynamic>> properties) async {
    throw UnimplementedError('sika_storage package not available');
  }

  Future<List<Map<String, dynamic>>?> getCachedProperties() async {
    throw UnimplementedError('sika_storage package not available');
  }

  Future<void> createPropertyConversation({
    required String participantId,
    required String propertyId,
    required String propertyName,
  }) async {
    throw UnimplementedError('sika_api_client package not available');
  }

  Future<void> initiatePropertyPayment({
    required double amount,
    required String propertyId,
    required String description,
  }) async {
    throw UnimplementedError('sika_api_client package not available');
  }

  Future<void> createDocumentDelivery({
    required dynamic pickupAddress,
    required dynamic deliveryAddress,
    required dynamic package,
  }) async {
    throw UnimplementedError('sika_api_client package not available');
  }
}

// Riverpod providers pour l'intégration SIKA

/// Provider pour le service d'intégration SIKA
final sikaIntegrationServiceProvider = Provider<SikaIntegrationService>((ref) {
  final service = SikaIntegrationService();

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

// TODO: Uncomment when sika_api_client and sika_storage packages are available
// /// Provider pour le client API SIKA
// final sikaApiClientProvider = Provider<SikaApiClient>((ref) {
//   final integrationService = ref.watch(sikaIntegrationServiceProvider);
//   return integrationService.apiClient;
// });
//
// /// Provider pour le service de stockage SIKA
// final sikaStorageServiceProvider = Provider<SQLiteStorageService>((ref) {
//   final integrationService = ref.watch(sikaIntegrationServiceProvider);
//   return integrationService.storageService;
// });
//
// /// Provider pour le service de cache SIKA
// final sikaCacheServiceProvider = Provider<CacheService>((ref) {
//   final integrationService = ref.watch(sikaIntegrationServiceProvider);
//   return integrationService.cacheService;
// });
