import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../datasources/swa_cargo_remote_datasource.dart';
import '../models/swa_cargo_model.dart';

/// Repository pour les transports de marchandises LOTO dans SWA
class SwaCargoRepository {
  final SwaCargoRemoteDataSource _remoteDataSource;
  final Logger _logger = Logger();

  SwaCargoRepository({
    required SwaCargoRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  /// Créer un transport de marchandises pour une propriété
  Future<SwaCargoTransport> createPropertyCargoTransport({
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
      _logger.i('Création transport cargo propriété: $propertyId');
      final cargoData = await _remoteDataSource.createPropertyCargoTransport(
        propertyId: propertyId,
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        cargoType: cargoType,
        description: description,
        weight: weight,
        volume: volume,
        priority: priority,
        specialInstructions: specialInstructions,
        estimatedValue: estimatedValue,
      );
      return SwaCargoTransport.fromJson(cargoData);
    } catch (e) {
      _logger.e('Erreur création transport cargo propriété: $e');
      throw Exception('Impossible de créer le transport: ${e.toString()}');
    }
  }

  /// Récupérer le statut de transport de marchandises d'une propriété
  Future<SwaCargoTransportStatus?> getPropertyCargoTransportStatus(String propertyId) async {
    try {
      _logger.i('Récupération statut transport cargo propriété: $propertyId');
      final statusData = await _remoteDataSource.getPropertyCargoTransportStatus(propertyId);
      if (statusData['cargo_transport_status'] != null) {
        return SwaCargoTransportStatus.fromJson(statusData['cargo_transport_status']);
      }
      return null;
    } catch (e) {
      _logger.e('Erreur récupération statut transport cargo propriété: $e');
      throw Exception('Impossible de récupérer le statut: ${e.toString()}');
    }
  }

  /// Suivre un transport de marchandises en temps réel
  Future<SwaCargoTracking> trackCargoTransport(String transportId) async {
    try {
      _logger.i('Suivi transport cargo: $transportId');
      final trackingData = await _remoteDataSource.trackCargoTransport(transportId);
      return SwaCargoTracking.fromJson(trackingData['tracking']);
    } catch (e) {
      _logger.e('Erreur suivi transport cargo: $e');
      throw Exception('Impossible de suivre le transport: ${e.toString()}');
    }
  }

  /// Annuler un transport de marchandises
  Future<SwaCargoCancellation> cancelCargoTransport({
    required String transportId,
    required String reason,
  }) async {
    try {
      _logger.i('Annulation transport cargo: $transportId');
      final cancellationData = await _remoteDataSource.cancelCargoTransport(
        transportId: transportId,
        reason: reason,
      );
      return SwaCargoCancellation.fromJson(cancellationData['cancellation']);
    } catch (e) {
      _logger.e('Erreur annulation transport cargo: $e');
      throw Exception('Impossible d\'annuler le transport: ${e.toString()}');
    }
  }

  /// Récupérer les transports de marchandises actifs de l'utilisateur
  Future<List<SwaCargoTransport>> getActiveCargoTransports() async {
    _logger.i('Récupération transports cargo actifs');
    final transportsData = await _remoteDataSource.getActiveCargoTransports();
    _logger.i('Données reçues: $transportsData');
    _logger.i('Type des données: ${transportsData.runtimeType}');
    
    // Sur web, Dio peut retourner directement une liste au lieu d'un Map
    if (transportsData is List) {
      _logger.i('Données sont directement une List');
      return (transportsData as List)
          .map((data) => SwaCargoTransport.fromJson(data as Map<String, dynamic>))
          .toList();
    }
    
    final cargoTransportsList = transportsData['cargo_transports'];
    _logger.i('Liste transports: $cargoTransportsList');
    
    if (cargoTransportsList == null) {
      _logger.w('cargo_transports est null');
      return [];
    }
    
    if (cargoTransportsList is! List) {
      _logger.e('cargo_transports n\'est pas une List: ${cargoTransportsList.runtimeType}');
      return [];
    }
    
    return (cargoTransportsList as List)
        .map((data) => SwaCargoTransport.fromJson(data as Map<String, dynamic>))
        .toList();
  }

  /// Récupérer l'historique des transports de marchandises
  Future<List<SwaCargoTransport>> getCargoTransportHistory({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    _logger.i('Récupération historique transports cargo');
    final transportsData = await _remoteDataSource.getCargoTransportHistory(
      page: page,
      limit: limit,
      status: status,
    );
    _logger.i('Données historique reçues: $transportsData');
    _logger.i('Type des données: ${transportsData.runtimeType}');
    
    // Sur web, Dio peut retourner directement une liste au lieu d'un Map
    if (transportsData is List) {
      _logger.i('Données sont directement une List');
      return (transportsData as List)
          .map((data) => SwaCargoTransport.fromJson(data as Map<String, dynamic>))
          .toList();
    }
    
    final cargoTransportsList = transportsData['cargo_transports'];
    _logger.i('Liste historique: $cargoTransportsList');
    
    if (cargoTransportsList == null) {
      _logger.w('cargo_transports est null');
      return [];
    }
    
    if (cargoTransportsList is! List) {
      _logger.e('cargo_transports n\'est pas une List: ${cargoTransportsList.runtimeType}');
      return [];
    }
    
    return (cargoTransportsList as List)
        .map((data) => SwaCargoTransport.fromJson(data as Map<String, dynamic>))
        .toList();
  }

  /// Calculer le coût de transport de marchandises
  Future<SwaCargoCostCalculation> calculateCargoTransportCost({
    required String pickupAddress,
    required String deliveryAddress,
    double weight = 0.0,
    double volume = 0.0,
    String cargoType = 'furniture',
    String priority = 'normal',
    double estimatedValue = 0.0,
  }) async {
    try {
      _logger.i('Calcul coût transport cargo');
      final costData = await _remoteDataSource.calculateCargoTransportCost(
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        weight: weight,
        volume: volume,
        cargoType: cargoType,
        priority: priority,
        estimatedValue: estimatedValue,
      );
      return SwaCargoCostCalculation.fromJson(costData['cost_calculation']);
    } catch (e) {
      _logger.e('Erreur calcul coût transport cargo: $e');
      throw Exception('Impossible de calculer le coût: ${e.toString()}');
    }
  }

  /// Obtenir les types de marchandises supportés
  List<String> getSupportedCargoTypes() {
    return [
      'furniture',      // Meubles
      'materials',      // Matériaux de construction
      'equipment',      // Équipements
      'appliances',     // Électroménager
      'fixtures',       // Fixtures (lampes, etc.)
      'tools',          // Outils
      'supplies',       // Fournitures
      'decoration',     // Décoration
      'other',          // Autre
    ];
  }

  /// Obtenir les niveaux de priorité
  List<String> getPriorityLevels() {
    return [
      'normal',        // Transport standard
      'urgent',        // Transport urgent
      'express',       // Transport express
      'economy',       // Transport économique
    ];
  }

  /// Obtenir les types de véhicules disponibles
  List<String> getAvailableVehicleTypes() {
    return [
      'small_truck',    // Petit camion
      'medium_truck',   // Camion moyen
      'large_truck',    // Grand camion
      'van',            // Fourgon
      'pickup',         // Camionnette
      'trailer',        // Remorque
    ];
  }

  /// Obtenir les statuts de transport
  List<String> getCargoTransportStatuses() {
    return [
      'pending',        // En attente
      'confirmed',      // Confirmé
      'loading',        // Chargement
      'in_transit',     // En transit
      'unloading',      // Déchargement
      'completed',      // Terminé
      'cancelled',      // Annulé
      'delayed',        // Retardé
    ];
  }

  /// Vérifier si un transport peut être annulé
  bool canCancelCargoTransport(SwaCargoTransport transport) {
    return ['pending', 'confirmed'].contains(transport.status);
  }

  /// Vérifier si un transport peut être suivi
  bool canTrackCargoTransport(SwaCargoTransport transport) {
    return ['confirmed', 'loading', 'in_transit', 'unloading'].contains(transport.status);
  }

  /// Obtenir le temps de transport estimé
  Duration getEstimatedTransportTime(String cargoType, String priority, double distance) {
    // Temps estimé en minutes (base: 60 minutes pour 10km)
    int baseTime = 60;
    
    // Ajustement selon la distance
    if (distance > 0) {
      baseTime = (distance * 6).round(); // 6 minutes par km
    }
    
    // Ajustement selon le type de cargo
    switch (cargoType) {
      case 'furniture':
        baseTime = (baseTime * 1.2).round(); // +20% pour les meubles
        break;
      case 'materials':
        baseTime = (baseTime * 1.1).round(); // +10% pour les matériaux
        break;
      case 'equipment':
        baseTime = (baseTime * 1.3).round(); // +30% pour les équipements
        break;
      case 'appliances':
        baseTime = (baseTime * 1.25).round(); // +25% pour l'électroménager
        break;
      default:
        break;
    }
    
    // Ajustement selon la priorité
    switch (priority) {
      case 'urgent':
        baseTime = (baseTime * 0.7).round(); // -30%
        break;
      case 'express':
        baseTime = (baseTime * 0.5).round(); // -50%
        break;
      case 'economy':
        baseTime = (baseTime * 1.5).round(); // +50%
        break;
    }
    
    return Duration(minutes: baseTime);
  }

  /// Obtenir les recommandations de véhicule
  String getRecommendedVehicle({
    required String cargoType,
    required double weight,
    required double volume,
  }) {
    // Logique de recommandation de véhicule
    if (cargoType == 'furniture' && weight > 500) {
      return 'large_truck';
    } else if (cargoType == 'materials' && volume > 5) {
      return 'medium_truck';
    } else if (weight > 200 || volume > 2) {
      return 'small_truck';
    } else if (weight > 100 || volume > 1) {
      return 'van';
    } else {
      return 'pickup';
    }
  }

  /// Calculer l'empreinte carbone estimée
  double calculateCarbonFootprint({
    required double distance,
    required String vehicleType,
    required double weight,
  }) {
    // Facteurs d'émission CO2 (kg CO2 par km)
    Map<String, double> emissionFactors = {
      'small_truck': 0.25,
      'medium_truck': 0.35,
      'large_truck': 0.45,
      'van': 0.20,
      'pickup': 0.15,
      'trailer': 0.40,
    };
    
    double baseFactor = emissionFactors[vehicleType] ?? 0.25;
    double weightFactor = 1 + (weight / 1000); // Ajustement selon le poids
    
    return distance * baseFactor * weightFactor;
  }

  /// Obtenir les options d'assurance disponibles
  List<Map<String, dynamic>> getInsuranceOptions({
    required String cargoType,
    required double estimatedValue,
  }) {
    List<Map<String, dynamic>> options = [];
    
    if (estimatedValue > 0) {
      options.add({
        'type': 'basic',
        'name': 'Assurance de base',
        'coverage': 0.5, // 50% de la valeur
        'cost_rate': 0.02, // 2% de la valeur
        'description': 'Couverture contre les dommages de base',
      });
      
      options.add({
        'type': 'premium',
        'name': 'Assurance premium',
        'coverage': 0.8, // 80% de la valeur
        'cost_rate': 0.05, // 5% de la valeur
        'description': 'Couverture complète contre tous les risques',
      });
      
      if (cargoType == 'furniture' || cargoType == 'equipment') {
        options.add({
          'type': 'comprehensive',
          'name': 'Assurance complète',
          'coverage': 1.0, // 100% de la valeur
          'cost_rate': 0.08, // 8% de la valeur
          'description': 'Couverture totale avec remplacement',
        });
      }
    }
    
    return options;
  }
}
