// Service SWA Market - Livraison
// Intégration avec MOTO/LOTO pour les livraisons

import '../../../../core/services/swa_shipping_service.dart';

class MarketShippingService {
  final SwaShippingService _shippingService;

  MarketShippingService({required SwaShippingService shippingService})
      : _shippingService = shippingService;

  /// Calculer le prix de livraison pour un article market
  Future<Map<String, dynamic>> calculateDelivery({
    required double pickupLatitude,
    required double pickupLongitude,
    required double dropoffLatitude,
    required double dropoffLongitude,
    required String packageType,
    double? weightKg,
    bool isUrgent = false,
  }) async {
    return await _shippingService.calculateDeliveryPrice(
      pickupLatitude: pickupLatitude,
      pickupLongitude: pickupLongitude,
      dropoffLatitude: dropoffLatitude,
      dropoffLongitude: dropoffLongitude,
      packageType: packageType,
      weightKg: weightKg,
      isUrgent: isUrgent,
    );
  }

  /// Créer un checkout market (contrat + livraison)
  Future<Map<String, dynamic>> createCheckout({
    required String itemId,
    required String contractType,
    required double pickupLatitude,
    required double pickupLongitude,
    required String pickupAddress,
    required double dropoffLatitude,
    required double dropoffLongitude,
    required String dropoffAddress,
    required String deliveryType,
    required String recipientName,
    required String recipientPhone,
    bool isUrgent = false,
    List<Map<String, dynamic>>? items,
  }) async {
    return await _shippingService.createMarketCheckout(
      itemId: itemId,
      contractType: contractType,
      pickupLatitude: pickupLatitude,
      pickupLongitude: pickupLongitude,
      pickupAddress: pickupAddress,
      dropoffLatitude: dropoffLatitude,
      dropoffLongitude: dropoffLongitude,
      dropoffAddress: dropoffAddress,
      deliveryType: deliveryType,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      isUrgent: isUrgent,
      items: items,
    );
  }
}
