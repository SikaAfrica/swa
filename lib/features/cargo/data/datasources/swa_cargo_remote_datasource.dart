import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/config/swa_environment.dart';

/// Source de données distante — branchée sur le module central LOTO (/loto/transport/...)
class SwaCargoRemoteDataSource {
  final Dio _dio;
  final Logger _logger = Logger();

  SwaCargoRemoteDataSource({
    required Dio dio,
  }) : _dio = dio;

  /// Créer un transport de marchandises (cargo ou déménagement)
  Future<Map<String, dynamic>> createCargoTransport({
    required String pickupAddress,
    required String deliveryAddress,
    String cargoType = 'furniture',
    String? description,
    double weight = 0.0,
    double volume = 0.0,
    String priority = 'normal',
    String? specialInstructions,
    double estimatedValue = 0.0,
    String? propertyId,
  }) async {
    try {
      final response = await _dio.post(
        '/loto/transport/',
        data: {
          'pickup_address': pickupAddress,
          'delivery_address': deliveryAddress,
          'cargo_type': cargoType,
          'description': description ?? '',
          'weight': weight,
          'volume': volume,
          'priority': priority,
          if (specialInstructions != null) 'special_instructions': specialInstructions,
          'estimated_value': estimatedValue,
          if (propertyId != null) 'property_id': propertyId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data is Map<String, dynamic>
            ? response.data
            : {'transport': response.data};
      } else {
        throw Exception('Erreur création transport: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createCargoTransport: $e');
      rethrow;
    }
  }

  /// Récupérer un transport par ID
  Future<Map<String, dynamic>> getTransportById(String transportId) async {
    try {
      final response = await _dio.get('/loto/transport/$transportId');

      if (response.statusCode == 200) {
        return response.data is Map<String, dynamic>
            ? response.data
            : {};
      } else {
        throw Exception('Erreur récupération transport: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getTransportById: $e');
      rethrow;
    }
  }

  /// Suivre un transport en temps réel
  Future<Map<String, dynamic>> trackTransport(String transportId) async {
    try {
      final response = await _dio.get('/loto/transport/$transportId/tracking');

      if (response.statusCode == 200) {
        return response.data is Map<String, dynamic>
            ? response.data
            : {};
      } else {
        throw Exception('Erreur suivi transport: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API trackTransport: $e');
      rethrow;
    }
  }

  /// Annuler un transport
  Future<Map<String, dynamic>> cancelTransport({
    required String transportId,
    required String reason,
  }) async {
    try {
      final response = await _dio.patch(
        '/loto/transport/$transportId/status',
        queryParameters: {'status': 'cancelled'},
      );

      if (response.statusCode == 200) {
        return response.data is Map<String, dynamic>
            ? response.data
            : {};
      } else {
        throw Exception('Erreur annulation transport: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API cancelTransport: $e');
      rethrow;
    }
  }

  /// Récupérer les transports actifs de l'utilisateur
  Future<Map<String, dynamic>> getActiveCargoTransports() async {
    try {
      final response = await _dio.get(
        '/loto/transport/my',
        queryParameters: {'status': 'pending'},
      );

      if (response.statusCode == 200) {
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        } else {
          return {'cargo_transports': []};
        }
      } else {
        throw Exception('Erreur récupération transports actifs: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getActiveCargoTransports: $e');
      rethrow;
    }
  }

  /// Récupérer l'historique des transports
  Future<Map<String, dynamic>> getCargoTransportHistory({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'limit': limit,
      };

      if (status != null) {
        queryParams['status'] = status;
      }

      final response = await _dio.get(
        '/loto/transport/my',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        } else {
          return {'cargo_transports': []};
        }
      } else {
        throw Exception('Erreur récupération historique: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getCargoTransportHistory: $e');
      rethrow;
    }
  }
}
