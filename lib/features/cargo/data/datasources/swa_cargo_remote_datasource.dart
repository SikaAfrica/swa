import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/config/swa_environment.dart';

/// Source de données distante pour les transports de marchandises LOTO SWA
class SwaCargoRemoteDataSource {
  final Dio _dio;
  final Logger _logger = Logger();

  SwaCargoRemoteDataSource({
    required Dio dio,
  }) : _dio = dio;

  /// Créer un transport de marchandises pour une propriété
  Future<Map<String, dynamic>> createPropertyCargoTransport({
    required String propertyId,
    required String pickupAddress,
    required String deliveryAddress,
    String cargoType = 'furniture',
    required String description,
    double weight = 0.0,
    double volume = 0.0,
    String priority = 'normal',
    String? specialInstructions,
    double estimatedValue = 0.0,
  }) async {
    try {
      final response = await _dio.post(
        '/swa/properties/$propertyId/cargo-transport',
        data: {
          'pickup_address': pickupAddress,
          'delivery_address': deliveryAddress,
          'cargo_type': cargoType,
          'description': description,
          'weight': weight,
          'volume': volume,
          'priority': priority,
          if (specialInstructions != null) 'special_instructions': specialInstructions,
          'estimated_value': estimatedValue,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur création transport cargo propriété: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createPropertyCargoTransport: $e');
      rethrow;
    }
  }

  /// Récupérer le statut de transport de marchandises d'une propriété
  Future<Map<String, dynamic>> getPropertyCargoTransportStatus(String propertyId) async {
    try {
      final response = await _dio.get(
        '/swa/properties/$propertyId/cargo-transport/status',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération statut transport cargo propriété: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getPropertyCargoTransportStatus: $e');
      rethrow;
    }
  }

  /// Suivre un transport de marchandises en temps réel
  Future<Map<String, dynamic>> trackCargoTransport(String transportId) async {
    try {
      final response = await _dio.post(
        '/swa/cargo-transports/$transportId/track',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur suivi transport cargo: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API trackCargoTransport: $e');
      rethrow;
    }
  }

  /// Annuler un transport de marchandises
  Future<Map<String, dynamic>> cancelCargoTransport({
    required String transportId,
    required String reason,
  }) async {
    try {
      final response = await _dio.post(
        '/swa/cargo-transports/$transportId/cancel',
        data: {
          'reason': reason,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur annulation transport cargo: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API cancelCargoTransport: $e');
      rethrow;
    }
  }

  /// Récupérer les transports de marchandises actifs de l'utilisateur
  Future<Map<String, dynamic>> getActiveCargoTransports() async {
    try {
      final response = await _dio.get(
        '/swa/cargo-transports/active',
      );
      
      _logger.i('Response status: ${response.statusCode}');
      _logger.i('Response data type: ${response.data.runtimeType}');
      _logger.i('Response data: ${response.data}');
      
      if (response.statusCode == 200) {
        // S'assurer que response.data est bien un Map
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        } else {
          _logger.e('Response data n\'est pas un Map: ${response.data.runtimeType}');
          // Sur web, Dio peut retourner autre chose, essayer de convertir
          return {'cargo_transports': []};
        }
      } else {
        _logger.e('Erreur récupération transports cargo actifs: ${response.statusCode}');
        throw Exception('Erreur récupération transports: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getActiveCargoTransports: $e');
      rethrow;
    }
  }

  /// Récupérer l'historique des transports de marchandises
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
        '/swa/cargo-transports/history',
        queryParameters: queryParams,
      );
      
      _logger.i('Response status: ${response.statusCode}');
      _logger.i('Response data type: ${response.data.runtimeType}');
      _logger.i('Response data: ${response.data}');
      
      if (response.statusCode == 200) {
        // S'assurer que response.data est bien un Map
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        } else {
          _logger.e('Response data n\'est pas un Map: ${response.data.runtimeType}');
          // Sur web, Dio peut retourner autre chose, essayer de convertir
          return {'cargo_transports': []};
        }
      } else {
        _logger.e('Erreur récupération historique transports cargo: ${response.statusCode}');
        throw Exception('Erreur récupération historique: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getCargoTransportHistory: $e');
      rethrow;
    }
  }

  /// Calculer le coût de transport de marchandises
  Future<Map<String, dynamic>> calculateCargoTransportCost({
    required String pickupAddress,
    required String deliveryAddress,
    double weight = 0.0,
    double volume = 0.0,
    String cargoType = 'furniture',
    String priority = 'normal',
    double estimatedValue = 0.0,
  }) async {
    try {
      final response = await _dio.post(
        '/swa/cargo/calculate-cost',
        data: {
          'pickup_address': pickupAddress,
          'delivery_address': deliveryAddress,
          'weight': weight,
          'volume': volume,
          'cargo_type': cargoType,
          'priority': priority,
          'estimated_value': estimatedValue,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur calcul coût transport cargo: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API calculateCargoTransportCost: $e');
      rethrow;
    }
  }
}
