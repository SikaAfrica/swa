import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/services/swa_api_service.dart';
import '../../../../core/services/token_service.dart';

/// Source de données distante pour les livraisons MOTO SWA
class SwaDeliveryRemoteDataSource {
  final SwaApiService _apiService;
  final TokenService _tokenService;
  final Logger _logger = Logger();

  SwaDeliveryRemoteDataSource({
    required SwaApiService apiService,
    required TokenService tokenService,
  })  : _apiService = apiService,
        _tokenService = tokenService;

  /// Créer une livraison pour une propriété
  Future<Map<String, dynamic>> createPropertyDelivery({
    required String propertyId,
    required String pickupAddress,
    required String deliveryAddress,
    String deliveryType = 'documents',
    String? deliveryInstructions,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/properties/$propertyId/delivery',
        data: {
          'pickup_address': pickupAddress,
          'delivery_address': deliveryAddress,
          'delivery_type': deliveryType,
          if (deliveryInstructions != null) 'delivery_instructions': deliveryInstructions,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur création livraison propriété: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API createPropertyDelivery: $e');
      rethrow;
    }
  }

  /// Récupérer le statut de livraison d'une propriété
  Future<Map<String, dynamic>> getPropertyDeliveryStatus(String propertyId) async {
    try {
      final response = await _apiService.get(
        '/swa/properties/$propertyId/delivery/status',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération statut livraison propriété: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getPropertyDeliveryStatus: $e');
      rethrow;
    }
  }

  /// Suivre une livraison en temps réel
  Future<Map<String, dynamic>> trackDelivery(String deliveryId) async {
    try {
      final response = await _apiService.post(
        '/swa/deliveries/$deliveryId/track',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur suivi livraison: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API trackDelivery: $e');
      rethrow;
    }
  }

  /// Annuler une livraison
  Future<Map<String, dynamic>> cancelDelivery({
    required String deliveryId,
    required String reason,
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/deliveries/$deliveryId/cancel',
        data: {
          'reason': reason,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur annulation livraison: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API cancelDelivery: $e');
      rethrow;
    }
  }

  /// Récupérer les livraisons actives de l'utilisateur
  Future<Map<String, dynamic>> getActiveDeliveries() async {
    try {
      final response = await _apiService.get(
        '/swa/deliveries/active',
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération livraisons actives: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getActiveDeliveries: $e');
      rethrow;
    }
  }

  /// Récupérer l'historique des livraisons
  Future<Map<String, dynamic>> getDeliveryHistory({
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
      
      final response = await _apiService.get(
        '/swa/deliveries/history',
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur récupération historique livraisons: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API getDeliveryHistory: $e');
      rethrow;
    }
  }

  /// Calculer le coût de livraison
  Future<Map<String, dynamic>> calculateDeliveryCost({
    required String pickupAddress,
    required String deliveryAddress,
    String deliveryType = 'documents',
    double packageWeight = 0.0,
    double packageValue = 0.0,
    String priority = 'normal',
  }) async {
    try {
      final response = await _apiService.post(
        '/swa/delivery/calculate-cost',
        data: {
          'pickup_address': pickupAddress,
          'delivery_address': deliveryAddress,
          'delivery_type': deliveryType,
          'package_weight': packageWeight,
          'package_value': packageValue,
          'priority': priority,
        },
      );
      
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Erreur calcul coût livraison: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Erreur API calculateDeliveryCost: $e');
      rethrow;
    }
  }
}
