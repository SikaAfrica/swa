import 'package:json_annotation/json_annotation.dart';

part 'swa_cargo_model.g.dart';

/// Modèle de transport de marchandises LOTO pour SWA
@JsonSerializable()
class SwaCargoTransport {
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
  final String createdAt;
  final String? confirmedAt;
  final String? loadingStartedAt;
  final String? inTransitAt;
  final String? unloadingStartedAt;
  final String? completedAt;
  final String? cancelledAt;
  final String? priority;
  final String? specialInstructions;
  final double? estimatedCost;
  final double? finalCost;
  final String? currency;
  final double? estimatedValue;
  final Map<String, dynamic>? context;
  final SwaCargoDriverInfo? driverInfo;
  final SwaCargoVehicleInfo? vehicleInfo;
  final SwaCargoTracking? tracking;

  const SwaCargoTransport({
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
    this.driverInfo,
    this.vehicleInfo,
    this.tracking,
  });

  factory SwaCargoTransport.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoTransportFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoTransportToJson(this);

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

  DateTime get createdAtDateTime {
    return DateTime.parse(createdAt);
  }

  DateTime? get confirmedAtDateTime {
    if (confirmedAt == null) return null;
    return DateTime.parse(confirmedAt!);
  }

  DateTime? get loadingStartedAtDateTime {
    if (loadingStartedAt == null) return null;
    return DateTime.parse(loadingStartedAt!);
  }

  DateTime? get inTransitAtDateTime {
    if (inTransitAt == null) return null;
    return DateTime.parse(inTransitAt!);
  }

  DateTime? get unloadingStartedAtDateTime {
    if (unloadingStartedAt == null) return null;
    return DateTime.parse(unloadingStartedAt!);
  }

  DateTime? get completedAtDateTime {
    if (completedAt == null) return null;
    return DateTime.parse(completedAt!);
  }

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

  String get displayValue {
    if (estimatedValue == null) return '--';
    return '${estimatedValue!.toStringAsFixed(0)} ${currency ?? 'XOF'}';
  }

  String get displayTime {
    final time = completedAt ?? unloadingStartedAt ?? inTransitAt ?? loadingStartedAt ?? confirmedAt ?? createdAt;
    final dateTime = DateTime.parse(time);
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'À l\'instant';
    } else if (diff.inHours < 1) {
      return 'Il y a ${diff.inMinutes} min';
    } else if (diff.inDays < 1) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays}j';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  /// Obtenir l'icône pour le statut
  String get statusIcon {
    switch (status) {
      case 'pending':
        return 'schedule';
      case 'confirmed':
        return 'check_circle';
      case 'loading':
        return 'inventory_2';
      case 'in_transit':
        return 'local_shipping';
      case 'unloading':
        return 'inventory';
      case 'completed':
        return 'done_all';
      case 'cancelled':
        return 'cancel';
      case 'delayed':
        return 'schedule';
      default:
        return 'help';
    }
  }

  /// Obtenir la couleur pour le statut
  String get statusColor {
    switch (status) {
      case 'pending':
        return '#FFA726'; // Orange
      case 'confirmed':
        return '#42A5F5'; // Bleu
      case 'loading':
        return '#7E57C2'; // Violet
      case 'in_transit':
        return '#26A69A'; // Teal
      case 'unloading':
        return '#9C27B0'; // Violet foncé
      case 'completed':
        return '#66BB6A'; // Vert
      case 'cancelled':
        return '#EF5350'; // Rouge
      case 'delayed':
        return '#FFA726'; // Orange
      default:
        return '#9E9E9E'; // Gris
    }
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

  /// Copier avec mise à jour
  SwaCargoTransport copyWith({
    String? id,
    String? userId,
    String? propertyId,
    String? propertyTitle,
    String? agentId,
    String? agentName,
    String? pickupAddress,
    String? deliveryAddress,
    String? cargoType,
    String? description,
    double? weight,
    double? volume,
    String? status,
    String? createdAt,
    String? confirmedAt,
    String? loadingStartedAt,
    String? inTransitAt,
    String? unloadingStartedAt,
    String? completedAt,
    String? cancelledAt,
    String? priority,
    String? specialInstructions,
    double? estimatedCost,
    double? finalCost,
    String? currency,
    double? estimatedValue,
    Map<String, dynamic>? context,
    SwaCargoDriverInfo? driverInfo,
    SwaCargoVehicleInfo? vehicleInfo,
    SwaCargoTracking? tracking,
  }) {
    return SwaCargoTransport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      propertyId: propertyId ?? this.propertyId,
      propertyTitle: propertyTitle ?? this.propertyTitle,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      cargoType: cargoType ?? this.cargoType,
      description: description ?? this.description,
      weight: weight ?? this.weight,
      volume: volume ?? this.volume,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      loadingStartedAt: loadingStartedAt ?? this.loadingStartedAt,
      inTransitAt: inTransitAt ?? this.inTransitAt,
      unloadingStartedAt: unloadingStartedAt ?? this.unloadingStartedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      priority: priority ?? this.priority,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      finalCost: finalCost ?? this.finalCost,
      currency: currency ?? this.currency,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      context: context ?? this.context,
      driverInfo: driverInfo ?? this.driverInfo,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      tracking: tracking ?? this.tracking,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoTransport &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SwaCargoTransport{id: $id, status: $status, cargoType: $cargoType}';
  }
}

/// Informations sur le chauffeur de cargo
@JsonSerializable()
class SwaCargoDriverInfo {
  final String id;
  final String name;
  final String phone;
  final String? photo;
  final double? rating;
  final int? transportsCount;
  final String? licenseNumber;
  final String? experience;
  final List<String>? certifications;
  final String? languages;

  const SwaCargoDriverInfo({
    required this.id,
    required this.name,
    required this.phone,
    this.photo,
    this.rating,
    this.transportsCount,
    this.licenseNumber,
    this.experience,
    this.certifications,
    this.languages,
  });

  factory SwaCargoDriverInfo.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoDriverInfoFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoDriverInfoToJson(this);

  String get displayRating {
    if (rating == null) return '--';
    return rating!.toStringAsFixed(1);
  }

  String get displayTransportsCount {
    if (transportsCount == null) return '--';
    return transportsCount.toString();
  }

  String get displayExperience {
    if (experience == null) return '--';
    return experience!;
  }

  bool get hasCertifications => certifications != null && certifications!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoDriverInfo &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Informations sur le véhicule de cargo
@JsonSerializable()
class SwaCargoVehicleInfo {
  final String id;
  final String type;
  final String brand;
  final String model;
  final String plateNumber;
  final String? color;
  final double? capacity;
  final String? capacityUnit;
  final double? maxWeight;
  final double? maxVolume;
  final int? manufactureYear;
  final String? insuranceNumber;
  final List<String>? features;

  const SwaCargoVehicleInfo({
    required this.id,
    required this.type,
    required this.brand,
    required this.model,
    required this.plateNumber,
    this.color,
    this.capacity,
    this.capacityUnit,
    this.maxWeight,
    this.maxVolume,
    this.manufactureYear,
    this.insuranceNumber,
    this.features,
  });

  factory SwaCargoVehicleInfo.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoVehicleInfoFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoVehicleInfoToJson(this);

  String get displayName {
    return '$brand $model';
  }

  String get displayType {
    switch (type) {
      case 'small_truck':
        return 'Petit camion';
      case 'medium_truck':
        return 'Camion moyen';
      case 'large_truck':
        return 'Grand camion';
      case 'van':
        return 'Fourgon';
      case 'pickup':
        return 'Camionnette';
      case 'trailer':
        return 'Remorque';
      default:
        return type;
    }
  }

  String get displayCapacity {
    if (capacity == null) return '--';
    if (capacityUnit != null) {
      return '${capacity!.toStringAsFixed(1)} $capacityUnit';
    }
    return capacity!.toStringAsFixed(1);
  }

  String get displayMaxWeight {
    if (maxWeight == null) return '--';
    return '${maxWeight!.toStringAsFixed(0)} kg';
  }

  String get displayMaxVolume {
    if (maxVolume == null) return '--';
    return '${maxVolume!.toStringAsFixed(1)} m³';
  }

  String get displayYear {
    if (manufactureYear == null) return '--';
    return manufactureYear.toString();
  }

  bool get hasFeatures => features != null && features!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoVehicleInfo &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Modèle de statut de transport de marchandises
@JsonSerializable()
class SwaCargoTransportStatus {
  final String transportId;
  final String status;
  final String? currentLocation;
  final String? estimatedDeliveryTime;
  final List<SwaCargoCheckpoint> checkpoints;
  final String? lastUpdated;
  final SwaCargoProgress progress;

  const SwaCargoTransportStatus({
    required this.transportId,
    required this.status,
    this.currentLocation,
    this.estimatedDeliveryTime,
    required this.checkpoints,
    this.lastUpdated,
    required this.progress,
  });

  factory SwaCargoTransportStatus.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoTransportStatusFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoTransportStatusToJson(this);

  DateTime? get lastUpdatedDateTime {
    if (lastUpdated == null) return null;
    return DateTime.parse(lastUpdated!);
  }

  DateTime? get estimatedDeliveryDateTime {
    if (estimatedDeliveryTime == null) return null;
    return DateTime.parse(estimatedDeliveryTime!);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoTransportStatus &&
          runtimeType == other.runtimeType &&
          transportId == other.transportId;

  @override
  int get hashCode => transportId.hashCode;
}

/// Progression de transport de marchandises
@JsonSerializable()
class SwaCargoProgress {
  final double percentage;
  final String currentStep;
  final List<String> completedSteps;
  final List<String> remainingSteps;
  final String? estimatedCompletionTime;
  final Map<String, dynamic>? metrics;

  const SwaCargoProgress({
    required this.percentage,
    required this.currentStep,
    required this.completedSteps,
    required this.remainingSteps,
    this.estimatedCompletionTime,
    this.metrics,
  });

  factory SwaCargoProgress.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoProgressFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoProgressToJson(this);

  DateTime? get estimatedCompletionDateTime {
    if (estimatedCompletionTime == null) return null;
    return DateTime.parse(estimatedCompletionTime!);
  }

  String get displayPercentage {
    return '${(percentage * 100).round()}%';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoProgress &&
          runtimeType == other.runtimeType &&
          percentage == other.percentage;

  @override
  int get hashCode => percentage.hashCode;
}

/// Point de contrôle de transport de marchandises
@JsonSerializable()
class SwaCargoCheckpoint {
  final String id;
  final String type;
  final String location;
  final String timestamp;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? photoUrl;
  final String? signatureUrl;
  final Map<String, dynamic>? metadata;

  const SwaCargoCheckpoint({
    required this.id,
    required this.type,
    required this.location,
    required this.timestamp,
    this.description,
    this.latitude,
    this.longitude,
    this.photoUrl,
    this.signatureUrl,
    this.metadata,
  });

  factory SwaCargoCheckpoint.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoCheckpointFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoCheckpointToJson(this);

  DateTime get timestampDateTime {
    return DateTime.parse(timestamp);
  }

  String get displayType {
    switch (type) {
      case 'pickup':
        return 'Enlèvement';
      case 'loading':
        return 'Chargement';
      case 'transit':
        return 'Transit';
      case 'unloading':
        return 'Déchargement';
      case 'delivery':
        return 'Livraison';
      case 'verification':
        return 'Vérification';
      default:
        return type;
    }
  }

  bool get hasPhoto => photoUrl != null;

  bool get hasSignature => signatureUrl != null;

  bool get hasLocation => latitude != null && longitude != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoCheckpoint &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Informations de suivi de transport de marchandises
@JsonSerializable()
class SwaCargoTracking {
  final String transportId;
  final String currentStatus;
  final String? driverLocation;
  final double? driverLatitude;
  final double? driverLongitude;
  final String? estimatedArrivalTime;
  final double? remainingDistance;
  final int? remainingTime;
  final List<SwaCargoCheckpoint> checkpoints;
  final String? lastUpdated;
  final SwaCargoSensorData? sensorData;

  const SwaCargoTracking({
    required this.transportId,
    required this.currentStatus,
    this.driverLocation,
    this.driverLatitude,
    this.driverLongitude,
    this.estimatedArrivalTime,
    this.remainingDistance,
    this.remainingTime,
    required this.checkpoints,
    this.lastUpdated,
    this.sensorData,
  });

  factory SwaCargoTracking.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoTrackingFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoTrackingToJson(this);

  DateTime? get lastUpdatedDateTime {
    if (lastUpdated == null) return null;
    return DateTime.parse(lastUpdated!);
  }

  DateTime? get estimatedArrivalDateTime {
    if (estimatedArrivalTime == null) return null;
    return DateTime.parse(estimatedArrivalTime!);
  }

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
      other is SwaCargoTracking &&
          runtimeType == other.runtimeType &&
          transportId == other.transportId;

  @override
  int get hashCode => transportId.hashCode;
}

/// Données des capteurs du véhicule
@JsonSerializable()
class SwaCargoSensorData {
  final double temperature;
  final double humidity;
  final double? pressure;
  final bool? doorOpen;
  final bool? engineOn;
  final double? fuelLevel;
  final double? batteryLevel;
  final double? speed;
  final String? lastUpdated;
  final Map<String, dynamic>? additionalSensors;

  const SwaCargoSensorData({
    required this.temperature,
    required this.humidity,
    this.pressure,
    this.doorOpen,
    this.engineOn,
    this.fuelLevel,
    this.batteryLevel,
    this.speed,
    this.lastUpdated,
    this.additionalSensors,
  });

  factory SwaCargoSensorData.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoSensorDataFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoSensorDataToJson(this);

  DateTime? get lastUpdatedDateTime {
    if (lastUpdated == null) return null;
    return DateTime.parse(lastUpdated!);
  }

  String get displayTemperature {
    return '${temperature.toStringAsFixed(1)}°C';
  }

  String get displayHumidity {
    return '${humidity.toStringAsFixed(1)}%';
  }

  String get displayPressure {
    if (pressure == null) return '--';
    return '${pressure!.toStringAsFixed(0)} hPa';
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
      other is SwaCargoSensorData &&
          runtimeType == other.runtimeType &&
          temperature == other.temperature &&
          humidity == other.humidity;

  @override
  int get hashCode => temperature.hashCode ^ humidity.hashCode;
}

/// Modèle d'annulation de transport de marchandises
@JsonSerializable()
class SwaCargoCancellation {
  final String transportId;
  final String reason;
  final String cancelledAt;
  final String? cancelledBy;
  final double? refundAmount;
  final String? refundStatus;
  final double? cancellationFee;

  const SwaCargoCancellation({
    required this.transportId,
    required this.reason,
    required this.cancelledAt,
    this.cancelledBy,
    this.refundAmount,
    this.refundStatus,
    this.cancellationFee,
  });

  factory SwaCargoCancellation.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoCancellationFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoCancellationToJson(this);

  DateTime get cancelledAtDateTime {
    return DateTime.parse(cancelledAt);
  }

  String get displayRefundAmount {
    if (refundAmount == null) return '0 XOF';
    return '${refundAmount!.toStringAsFixed(0)} XOF';
  }

  String get displayCancellationFee {
    if (cancellationFee == null) return '0 XOF';
    return '${cancellationFee!.toStringAsFixed(0)} XOF';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaCargoCancellation &&
          runtimeType == other.runtimeType &&
          transportId == other.transportId;

  @override
  int get hashCode => transportId.hashCode;
}

/// Modèle de calcul de coût de transport de marchandises
@JsonSerializable()
class SwaCargoCostCalculation {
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
  final Map<String, dynamic> breakdown;
  final double? insuranceCost;
  final double? carbonOffsetCost;

  const SwaCargoCostCalculation({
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
    required this.breakdown,
    this.insuranceCost,
    this.carbonOffsetCost,
  });

  factory SwaCargoCostCalculation.fromJson(Map<String, dynamic> json) =>
      _$SwaCargoCostCalculationFromJson(json);

  Map<String, dynamic> toJson() => _$SwaCargoCostCalculationToJson(this);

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

  Duration get estimatedDuration {
    return Duration(minutes: estimatedTime);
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
      other is SwaCargoCostCalculation &&
          runtimeType == other.runtimeType &&
          totalCost == other.totalCost;

  @override
  int get hashCode => totalCost.hashCode;
}
