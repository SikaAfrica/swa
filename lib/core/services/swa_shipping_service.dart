// Service SWA - Livraison (Intégration MOTO/LOTO)
// Calcule et organise les livraisons pour le marché immobilier

import 'package:dio/dio.dart';

class SwaShippingService {
  final Dio _dio;
  final String _baseUrl;

  SwaShippingService({
    required Dio dio,
    String? baseUrl,
  })  : _dio = dio,
       _baseUrl = baseUrl ?? 'http://localhost:8000';

  /// Calculer le prix de livraison SWA
  Future<Map<String, dynamic>> calculateDeliveryPrice({
    required double pickupLatitude,
    required double pickupLongitude,
    required double dropoffLatitude,
    required double dropoffLongitude,
    required String packageType, // documents, keys, furniture, heavy, mixed
    double? weightKg,
    bool isUrgent = false,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/swa/deliveries/calculate-price-public',
        data: {
          'pickup_latitude': pickupLatitude,
          'pickup_longitude': pickupLongitude,
          'dropoff_latitude': dropoffLatitude,
          'dropoff_longitude': dropoffLongitude,
          'package_type': packageType,
          'weight_kg': weightKg,
          'is_urgent': isUrgent,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Erreur calcul livraison: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Erreur calcul livraison: $e');
    }
  }

  /// Créer un checkout market (contrat + livraison)
  Future<Map<String, dynamic>> createMarketCheckout({
    required String itemId,
    required String contractType, // sale ou rent
    required double pickupLatitude,
    required double pickupLongitude,
    required String pickupAddress,
    required double dropoffLatitude,
    required double dropoffLongitude,
    required String dropoffAddress,
    required String deliveryType, // documents, keys, moving
    required String recipientName,
    required String recipientPhone,
    bool isUrgent = false,
    List<Map<String, dynamic>>? items, // Pour déménagement
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/swa/market/checkout',
        data: {
          'item_id': itemId,
          'contract_type': contractType,
          'pickup_latitude': pickupLatitude,
          'pickup_longitude': pickupLongitude,
          'pickup_address': pickupAddress,
          'dropoff_latitude': dropoffLatitude,
          'dropoff_longitude': dropoffLongitude,
          'dropoff_address': dropoffAddress,
          'delivery_type': deliveryType,
          'recipient_name': recipientName,
          'recipient_phone': recipientPhone,
          'is_urgent': isUrgent,
          'items': items,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Erreur checkout market: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Erreur checkout market: $e');
    }
  }
}
