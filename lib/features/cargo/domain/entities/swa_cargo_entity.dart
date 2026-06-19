/// Entité de transport de marchandises SWA
class SwaCargoTransportEntity {
  final String id;
  final String userId;
  final String propertyId;
  final String propertyTitle;
  final String agentId;
  final String agentName;
  final String pickupAddress;
  final String deliveryAddress;
  final String cargoType;
  final String description;
  final double weight;
  final double volume;
  final String status;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? loadingStartedAt;
  final DateTime? inTransitAt;
  final DateTime? unloadingStartedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? priority;
  final String? specialInstructions;
  final double? estimatedCost;
  final double? finalCost;
  final String? currency;
  final double? estimatedValue;
  final Map<String, dynamic>? context;

  const SwaCargoTransportEntity({
    required this.id,
    required this.userId,
    required this.propertyId,
    required this.propertyTitle,
    required this.agentId,
    required this.agentName,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.cargoType,
    required this.description,
    required this.weight,
    required this.volume,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
    this.loadingStartedAt,
    this.inTransitAt,
    this.unloadingStartedAt,
    this.completedAt,
    this.cancelledAt,
    this.priority,
    this.specialInstructions,
    this.estimatedCost,
    this.finalCost,
    this.currency,
    this.estimatedValue,
    this.context,
  });

  /// Getters pour l'affichage
  String get displayStatus {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'confirmed':
        return 'Confirmé';
      case 'loading':
        return 'Chargement';
      case 'in_transit':
        return 'En transit';
      case 'unloading':
        return 'Déchargement';
      case 'completed':
        return 'Terminé';
      case 'cancelled':
        return 'Annulé';
      case 'delayed':
        return 'Retardé';
      default:
        return status;
    }
  }

  String get displayCargoType {
    switch (cargoType) {
      case 'furniture':
        return 'Meubles';
      case 'materials':
        return 'Matériaux';
      case 'equipment':
        return 'Équipements';
      case 'appliances':
        return 'Électroménager';
      case 'fixtures':
        return 'Fixtures';
      case 'tools':
        return 'Outils';
      case 'supplies':
        return 'Fournitures';
      case 'decoration':
        return 'Décoration';
      case 'other':
        return 'Autre';
      default:
        return cargoType;
    }
  }

  String get displayPriority {
    switch (priority) {
      case 'urgent':
        return 'Urgent';
      case 'express':
        return 'Express';
      case 'economy':
        return 'Économique';
      case 'normal':
      default:
        return 'Normal';
    }
  }

  bool get isActive => ['pending', 'confirmed', 'loading', 'in_transit', 'unloading'].contains(status);

  bool get isCompleted => ['completed', 'cancelled', 'delayed'].contains(status);

  bool get canCancel => ['pending', 'confirmed'].contains(status);

  bool get canTrack => ['confirmed', 'loading', 'in_transit', 'unloading'].contains(status);

  String get displayCost {
    final cost = finalCost ?? estimatedCost;
    if (cost == null) return '--';
    return '${cost.toStringAsFixed(0)} ${currency ?? 'XOF'}';
  }

  String get displayWeight {
    if (weight < 1) {
      return '${(weight * 1000).round()} g';
    }
    return '${weight.toStringAsFixed(1)} kg';
  }

  String get displayVolume {
    if (volume < 1) {
      return '${(volume * 1000).round()} L';
    }
    return '${volume.toStringAsFixed(1)} m³';
  }

  /// Obtenir la progression en pourcentage
  double get progressPercentage {
    switch (status) {
      case 'pending':
        return 0.0;
      case 'confirmed':
        return 0.1;
      case 'loading':
        return 0.3;
      case 'in_transit':
        return 0.6;
      case 'unloading':
        return 0.8;
      case 'completed':
        return 1.0;
      case 'cancelled':
        return 0.0;
      case 'delayed':
        return 0.4;
      default:
        return 0.0;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoTransportEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Entité de suivi de transport de marchandises SWA
class SwaCargoTrackingEntity {
  final String transportId;
  final String currentStatus;
  final String? driverLocation;
  final double? driverLatitude;
  final double? driverLongitude;
  final String? estimatedArrivalTime;
  final double? remainingDistance;
  final int? remainingTime;
  final DateTime lastUpdated;
  final SwaCargoSensorDataEntity? sensorData;

  const SwaCargoTrackingEntity({
    required this.transportId,
    required this.currentStatus,
    this.driverLocation,
    this.driverLatitude,
    this.driverLongitude,
    this.estimatedArrivalTime,
    this.remainingDistance,
    this.remainingTime,
    required this.lastUpdated,
    this.sensorData,
  });

  String get displayRemainingDistance {
    if (remainingDistance == null) return '--';
    if (remainingDistance! < 1) {
      return '${(remainingDistance! * 1000).round()} m';
    }
    return '${remainingDistance!.toStringAsFixed(1)} km';
  }

  String get displayRemainingTime {
    if (remainingTime == null) return '--';
    final hours = remainingTime! ~/ 60;
    final minutes = remainingTime! % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else {
      return '${minutes}min';
    }
  }

  bool get hasDriverLocation => driverLatitude != null && driverLongitude != null;

  bool get hasSensorData => sensorData != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoTrackingEntity &&
          runtimeType == other.runtimeType &&
          transportId == other.transportId;

  @override
  int get hashCode => transportId.hashCode;
}

/// Entité de données des capteurs SWA
class SwaCargoSensorDataEntity {
  final double temperature;
  final double humidity;
  final double? pressure;
  final bool? doorOpen;
  final bool? engineOn;
  final double? fuelLevel;
  final double? batteryLevel;
  final double? speed;
  final DateTime lastUpdated;

  const SwaCargoSensorDataEntity({
    required this.temperature,
    required this.humidity,
    this.pressure,
    this.doorOpen,
    this.engineOn,
    this.fuelLevel,
    this.batteryLevel,
    this.speed,
    required this.lastUpdated,
  });

  String get displayTemperature {
    return '${temperature.toStringAsFixed(1)}°C';
  }

  String get displayHumidity {
    return '${humidity.toStringAsFixed(1)}%';
  }

  String get displayFuelLevel {
    if (fuelLevel == null) return '--';
    return '${(fuelLevel! * 100).round()}%';
  }

  String get displayBatteryLevel {
    if (batteryLevel == null) return '--';
    return '${(batteryLevel! * 100).round()}%';
  }

  String get displaySpeed {
    if (speed == null) return '--';
    return '${speed!.toStringAsFixed(0)} km/h';
  }

  bool get hasAlerts {
    return temperature > 30 || 
           humidity > 80 || 
           (fuelLevel != null && fuelLevel! < 0.2) ||
           (batteryLevel != null && batteryLevel! < 0.2);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoSensorDataEntity &&
          runtimeType == other.runtimeType &&
          temperature == other.temperature &&
          humidity == other.humidity;

  @override
  int get hashCode => temperature.hashCode ^ humidity.hashCode;
}

/// Entité de calcul de coût de transport de marchandises SWA
class SwaCargoCostCalculationEntity {
  final double baseCost;
  final double distanceCost;
  final double weightCost;
  final double volumeCost;
  final double priorityCost;
  final double typeCost;
  final double totalCost;
  final String currency;
  final double distance;
  final int estimatedTime;
  final double? insuranceCost;
  final double? carbonOffsetCost;

  const SwaCargoCostCalculationEntity({
    required this.baseCost,
    required this.distanceCost,
    required this.weightCost,
    required this.volumeCost,
    required this.priorityCost,
    required this.typeCost,
    required this.totalCost,
    required this.currency,
    required this.distance,
    required this.estimatedTime,
    this.insuranceCost,
    this.carbonOffsetCost,
  });

  String get displayTotalCost {
    return '${totalCost.toStringAsFixed(0)} $currency';
  }

  String get displayDistance {
    if (distance < 1) {
      return '${(distance * 1000).round()} m';
    }
    return '${distance.toStringAsFixed(1)} km';
  }

  String get displayEstimatedTime {
    final hours = estimatedTime ~/ 60;
    final minutes = estimatedTime % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else {
      return '${minutes}min';
    }
  }

  String get displayInsuranceCost {
    if (insuranceCost == null) return '0 $currency';
    return '${insuranceCost!.toStringAsFixed(0)} $currency';
  }

  String get displayCarbonOffsetCost {
    if (carbonOffsetCost == null) return '0 $currency';
    return '${carbonOffsetCost!.toStringAsFixed(0)} $currency';
  }

  double get totalWithExtras {
    double total = totalCost;
    if (insuranceCost != null) total += insuranceCost!;
    if (carbonOffsetCost != null) total += carbonOffsetCost!;
    return total;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoCostCalculationEntity &&
          runtimeType == other.runtimeType &&
          totalCost == other.totalCost;

  @override
  int get hashCode => totalCost.hashCode;
}
