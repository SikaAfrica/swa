import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../datasources/swa_delivery_remote_datasource.dart';
import '../models/swa_delivery_model.dart';

/// Repository pour les livraisons MOTO dans SWA
class SwaDeliveryRepository {
  final SwaDeliveryRemoteDataSource _remoteDataSource;
  final Logger _logger = Logger();

  SwaDeliveryRepository({
    required SwaDeliveryRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  /// Créer une livraison pour une propriété
  Future<SwaDelivery> createPropertyDelivery({
    required String propertyId,
    required String pickupAddress,
    required String deliveryAddress,
    String deliveryType = 'documents',
    String? deliveryInstructions,
  }) async {
    try {
      _logger.i('Création livraison propriété: $propertyId');
      final deliveryData = await _remoteDataSource.createPropertyDelivery(
        propertyId: propertyId,
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        deliveryType: deliveryType,
        deliveryInstructions: deliveryInstructions,
      );
      return SwaDelivery.fromJson(deliveryData);
    } catch (e) {
      _logger.e('Erreur création livraison propriété: $e');
      throw Exception('Impossible de créer la livraison: ${e.toString()}');
    }
  }

  /// Récupérer le statut de livraison d'une propriété
  Future<SwaDeliveryStatus?> getPropertyDeliveryStatus(String propertyId) async {
    try {
      _logger.i('Récupération statut livraison propriété: $propertyId');
      final statusData = await _remoteDataSource.getPropertyDeliveryStatus(propertyId);
      if (statusData['delivery_status'] != null) {
        return SwaDeliveryStatus.fromJson(statusData['delivery_status']);
      }
      return null;
    } catch (e) {
      _logger.e('Erreur récupération statut livraison propriété: $e');
      throw Exception('Impossible de récupérer le statut: ${e.toString()}');
    }
  }

  /// Suivre une livraison en temps réel
  Future<SwaDeliveryTracking> trackDelivery(String deliveryId) async {
    try {
      _logger.i('Suivi livraison: $deliveryId');
      final trackingData = await _remoteDataSource.trackDelivery(deliveryId);
      return SwaDeliveryTracking.fromJson(trackingData['tracking']);
    } catch (e) {
      _logger.e('Erreur suivi livraison: $e');
      throw Exception('Impossible de suivre la livraison: ${e.toString()}');
    }
  }

  /// Annuler une livraison
  Future<SwaDeliveryCancellation> cancelDelivery({
    required String deliveryId,
    required String reason,
  }) async {
    try {
      _logger.i('Annulation livraison: $deliveryId');
      final cancellationData = await _remoteDataSource.cancelDelivery(
        deliveryId: deliveryId,
        reason: reason,
      );
      return SwaDeliveryCancellation.fromJson(cancellationData['cancellation']);
    } catch (e) {
      _logger.e('Erreur annulation livraison: $e');
      throw Exception('Impossible d\'annuler la livraison: ${e.toString()}');
    }
  }

  /// Récupérer les livraisons actives de l'utilisateur
  Future<List<SwaDelivery>> getActiveDeliveries() async {
    try {
      _logger.i('Récupération livraisons actives');
      final deliveriesData = await _remoteDataSource.getActiveDeliveries();
      final raw = deliveriesData['deliveries'] as List? ?? const [];
      return raw
          .map<SwaDelivery>(
              (data) => SwaDelivery.fromJson(Map<String, dynamic>.from(data as Map)))
          .toList();
    } catch (e) {
      _logger.e('Erreur récupération livraisons actives: $e');
      throw Exception('Impossible de récupérer les livraisons actives: ${e.toString()}');
    }
  }

  /// Récupérer l'historique des livraisons
  Future<List<SwaDelivery>> getDeliveryHistory({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      _logger.i('Récupération historique livraisons');
      final deliveriesData = await _remoteDataSource.getDeliveryHistory(
        page: page,
        limit: limit,
        status: status,
      );
      final raw = deliveriesData['deliveries'] as List? ?? const [];
      return raw
          .map<SwaDelivery>(
              (data) => SwaDelivery.fromJson(Map<String, dynamic>.from(data as Map)))
          .toList();
    } catch (e) {
      _logger.e('Erreur récupération historique livraisons: $e');
      throw Exception('Impossible de récupérer l\'historique: ${e.toString()}');
    }
  }

  /// Calculer le coût de livraison
  Future<SwaDeliveryCostCalculation> calculateDeliveryCost({
    required String pickupAddress,
    required String deliveryAddress,
    String deliveryType = 'documents',
    double packageWeight = 0.0,
    double packageValue = 0.0,
    String priority = 'normal',
  }) async {
    try {
      _logger.i('Calcul coût livraison');
      final costData = await _remoteDataSource.calculateDeliveryCost(
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        deliveryType: deliveryType,
        packageWeight: packageWeight,
        packageValue: packageValue,
        priority: priority,
      );
      return SwaDeliveryCostCalculation.fromJson(costData['cost_calculation']);
    } catch (e) {
      _logger.e('Erreur calcul coût livraison: $e');
      throw Exception('Impossible de calculer le coût: ${e.toString()}');
    }
  }

  /// Obtenir les types de livraison supportés
  List<String> getSupportedDeliveryTypes() {
    return [
      'documents',     // Documents, contrats, clés
      'keys',          // Clés de propriété
      'materials',     // Petits matériaux de construction
      'samples',       // Échantillons, plans
      'signage',       // Panneaux, affiches
      'small_items',   // Petits objets divers
    ];
  }

  /// Obtenir les niveaux de priorité
  List<String> getPriorityLevels() {
    return [
      'normal',        // Livraison standard
      'urgent',        // Livraison urgente
      'express',       // Livraison express
    ];
  }

  /// Obtenir les statuts de livraison
  List<String> getDeliveryStatuses() {
    return [
      'pending',       // En attente
      'confirmed',     // Confirmée
      'picked_up',     // Enlevée
      'in_transit',    // En transit
      'delivered',     // Livrée
      'cancelled',     // Annulée
      'failed',        // Échouée
    ];
  }

  /// Vérifier si une livraison peut être annulée
  bool canCancelDelivery(SwaDelivery delivery) {
    return ['pending', 'confirmed'].contains(delivery.status);
  }

  /// Vérifier si une livraison peut être suivie
  bool canTrackDelivery(SwaDelivery delivery) {
    return ['confirmed', 'picked_up', 'in_transit'].contains(delivery.status);
  }

  /// Obtenir le temps de livraison estimé
  Duration getEstimatedDeliveryTime(String deliveryType, String priority) {
    // Temps estimé en minutes
    int baseTime = 30; // Temps de base pour documents
    
    switch (deliveryType) {
      case 'documents':
        baseTime = 30;
        break;
      case 'keys':
        baseTime = 25;
        break;
      case 'materials':
        baseTime = 45;
        break;
      case 'samples':
        baseTime = 35;
        break;
      case 'signage':
        baseTime = 40;
        break;
      case 'small_items':
        baseTime = 30;
        break;
    }
    
    switch (priority) {
      case 'normal':
        break;
      case 'urgent':
        baseTime = (baseTime * 0.7).round();
        break;
      case 'express':
        baseTime = (baseTime * 0.5).round();
        break;
    }
    
    return Duration(minutes: baseTime);
  }
}
