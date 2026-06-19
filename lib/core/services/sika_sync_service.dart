import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'sika_auth_integration.dart';
import '../config/swa_environment.dart';
import 'data_validators.dart';

/// Service de synchronisation SWA ↔ SIKA
/// Permet d'envoyer des données depuis l'app mobile SWA vers SIKA
/// et de recevoir des données depuis SIKA vers l'app mobile
/// 
/// Améliorations :
/// - Validation des données avant envoi
/// - Versioning dans les headers
/// - Configuration centralisée
class SikaSyncService {
  final SikaAuthIntegration _authIntegration;
  late final Dio _dio;

  SikaSyncService(this._authIntegration) {
    // Utiliser la base URL depuis la configuration ou depuis l'auth integration
    final baseUrl = _authIntegration.dio.options.baseUrl.isNotEmpty
        ? _authIntegration.dio.options.baseUrl
        : SwaAppConfig.apiBaseUrl;
    
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: SwaAppConfig.connectTimeout,
      receiveTimeout: SwaAppConfig.receiveTimeout,
      headers: {
        ...SwaAppConfig.defaultHeaders,
        'X-App-Name': SwaAppConfig.appName,
      },
    ));
  }

  /// Envoyer des données vers SIKA (quand on crée/modifie dans l'app mobile)
  /// Exemple: créer une propriété dans l'app mobile SWA → sync vers SIKA
  /// 
  /// Améliorations :
  /// - Validation des données avant envoi
  /// - Versioning dans les headers
  Future<bool> sendDataToSika({
    required String dataType,
    required Map<String, dynamic> data,
    String action = 'create',
  }) async {
    try {
      final token = _authIntegration.currentToken;
      if (token == null) {
        print('⚠️ SWA: Pas de token SIKA, impossible de synchroniser');
        return false;
      }

      // 1. Valider les données avant envoi
      Map<String, dynamic>? validatedData;
      try {
        validatedData = SwaDataValidator.validateData(dataType, data);
      } on ValidationException catch (e) {
        print('❌ SWA: Validation échouée: $e');
        return false;
      }

      if (validatedData == null) {
        print('❌ SWA: Données invalides après validation');
        return false;
      }

      // 2. Préparer les données avec métadonnées de versioning
      final syncPayload = {
        'sourceApp': SwaAppConfig.appName,
        'appVersion': SwaAppConfig.appVersion,
        'apiVersion': SwaAppConfig.apiVersion,
        'dataType': dataType,
        'data': validatedData,
        'space': 'swa',
        'action': action,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // 3. Envoyer avec headers de versioning
      final response = await _dio.post(
        SwaAppConfig.integrationApiBasePath + '/receive',
        data: syncPayload,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'X-SWA-Version': SwaAppConfig.appVersion,
            'X-API-Version': SwaAppConfig.apiVersion,
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ SWA → SIKA: Données synchronisées ($dataType, $action, v${SwaAppConfig.appVersion})');
        return true;
      }

      return false;
    } catch (e) {
      print('❌ Erreur sync SWA → SIKA: $e');
      return false;
    }
  }

  /// Récupérer les données depuis SIKA (si créées/modifiées dans SIKA)
  Future<List<Map<String, dynamic>>> fetchDataFromSika({
    String? dataType,
    DateTime? since,
  }) async {
    try {
      final token = _authIntegration.currentToken;
      if (token == null) {
        print('⚠️ SWA: Pas de token SIKA, impossible de récupérer les données');
        return [];
      }

      final queryParams = <String, dynamic>{
        'sourceApp': SwaAppConfig.appName,
        'appVersion': SwaAppConfig.appVersion,
        'apiVersion': SwaAppConfig.apiVersion,
      };
      
      if (dataType != null) queryParams['dataType'] = dataType;
      if (since != null) queryParams['since'] = since.toIso8601String();

      final response = await _dio.get(
        SwaAppConfig.integrationApiBasePath + '/fetch',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'X-SWA-Version': SwaAppConfig.appVersion,
            'X-API-Version': SwaAppConfig.apiVersion,
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> dataList = response.data['data'] ?? [];
        return dataList.cast<Map<String, dynamic>>();
      }

      return [];
    } catch (e) {
      print('❌ Erreur récupération données SIKA → SWA: $e');
      return [];
    }
  }

  /// Synchroniser une propriété créée/modifiée vers SIKA
  Future<bool> syncProperty({
    required Map<String, dynamic> propertyData,
    String action = 'create',
  }) async {
    return await sendDataToSika(
      dataType: 'property',
      data: propertyData,
      action: action,
    );
  }

  /// Récupérer les propriétés depuis SIKA
  Future<List<Map<String, dynamic>>> fetchPropertiesFromSika({DateTime? since}) async {
    return await fetchDataFromSika(
      dataType: 'property',
      since: since,
    );
  }
}

/// Provider pour le service de synchronisation SWA
final sikaSyncServiceProvider = Provider<SikaSyncService>((ref) {
  final authIntegration = SikaAuthIntegration();
  return SikaSyncService(authIntegration);
});

