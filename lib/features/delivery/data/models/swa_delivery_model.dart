import 'package:json_annotation/json_annotation.dart';

part 'swa_delivery_model.g.dart';

/// Modèle de livraison MOTO pour SWA
@JsonSerializable()
class SwaDelivery {
  final String id;
  final String userId;
  final String propertyId;
  final String propertyTitle;
  final String agentId;
  final String agentName;
  final String pickupAddress;
  final String deliveryAddress;
  final String deliveryType;
  final String status;
  final String createdAt;
  final String? confirmedAt;
  final String? pickedUpAt;
  final String? deliveredAt;
  final String? cancelledAt;
  final String? deliveryInstructions;
  final double? estimatedCost;
  final double? finalCost;
  final String? currency;
  final String? priority;
  final Map<String, dynamic>? context;
  final SwaDeliveryDriverInfo? driverInfo;
  final SwaDeliveryVehicleInfo? vehicleInfo;
  final SwaDeliveryTracking? tracking;

  const SwaDelivery({
    required this.id,
    required this.userId,
    required this.propertyId,
    required this.propertyTitle,
    required this.agentId,
    required this.agentName,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.deliveryType,
    required this.status,
    required this.createdAt,
    this.confirmedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.cancelledAt,
    this.deliveryInstructions,
    this.estimatedCost,
    this.finalCost,
    this.currency,
    this.priority,
    this.context,
    this.driverInfo,
    this.vehicleInfo,
    this.tracking,
  });

  factory SwaDelivery.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryToJson(this);

  /// Getters pour l'affichage
  String get displayStatus {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'confirmed':
        return 'Confirmée';
      case 'picked_up':
        return 'Enlevée';
      case 'in_transit':
        return 'En transit';
      case 'delivered':
        return 'Livrée';
      case 'cancelled':
        return 'Annulée';
      case 'failed':
        return 'Échouée';
      default:
        return status;
    }
  }

  String get displayDeliveryType {
    switch (deliveryType) {
      case 'documents':
        return 'Documents';
      case 'keys':
        return 'Clés';
      case 'materials':
        return 'Matériaux';
      case 'samples':
        return 'Échantillons';
      case 'signage':
        return 'Panneaux';
      case 'small_items':
        return 'Petits objets';
      default:
        return deliveryType;
    }
  }

  String get displayPriority {
    switch (priority) {
      case 'urgent':
        return 'Urgent';
      case 'express':
        return 'Express';
      case 'normal':
      default:
        return 'Normal';
    }
  }

  bool get isActive => ['pending', 'confirmed', 'picked_up', 'in_transit'].contains(status);

  bool get isCompleted => ['delivered', 'cancelled', 'failed'].contains(status);

  bool get canCancel => ['pending', 'confirmed'].contains(status);

  bool get canTrack => ['confirmed', 'picked_up', 'in_transit'].contains(status);

  DateTime get createdAtDateTime {
    return DateTime.parse(createdAt);
  }

  DateTime? get confirmedAtDateTime {
    if (confirmedAt == null) return null;
    return DateTime.parse(confirmedAt!);
  }

  DateTime? get pickedUpAtDateTime {
    if (pickedUpAt == null) return null;
    return DateTime.parse(pickedUpAt!);
  }

  DateTime? get deliveredAtDateTime {
    if (deliveredAt == null) return null;
    return DateTime.parse(deliveredAt!);
  }

  String get displayCost {
    final cost = finalCost ?? estimatedCost;
    if (cost == null) return '--';
    return '${cost.toStringAsFixed(0)} ${currency ?? 'XOF'}';
  }

  String get displayTime {
    final time = deliveredAt ?? pickedUpAt ?? confirmedAt ?? createdAt;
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
      case 'picked_up':
        return 'local_shipping';
      case 'in_transit':
        return 'directions_bike';
      case 'delivered':
        return 'done_all';
      case 'cancelled':
        return 'cancel';
      case 'failed':
        return 'error';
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
      case 'picked_up':
        return '#7E57C2'; // Violet
      case 'in_transit':
        return '#26A69A'; // Teal
      case 'delivered':
        return '#66BB6A'; // Vert
      case 'cancelled':
        return '#EF5350'; // Rouge
      case 'failed':
        return '#EF5350'; // Rouge
      default:
        return '#9E9E9E'; // Gris
    }
  }

  /// Copier avec mise à jour
  SwaDelivery copyWith({
    String? id,
    String? userId,
    String? propertyId,
    String? propertyTitle,
    String? agentId,
    String? agentName,
    String? pickupAddress,
    String? deliveryAddress,
    String? deliveryType,
    String? status,
    String? createdAt,
    String? confirmedAt,
    String? pickedUpAt,
    String? deliveredAt,
    String? cancelledAt,
    String? deliveryInstructions,
    double? estimatedCost,
    double? finalCost,
    String? currency,
    String? priority,
    Map<String, dynamic>? context,
    SwaDeliveryDriverInfo? driverInfo,
    SwaDeliveryVehicleInfo? vehicleInfo,
    SwaDeliveryTracking? tracking,
  }) {
    return SwaDelivery(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      propertyId: propertyId ?? this.propertyId,
      propertyTitle: propertyTitle ?? this.propertyTitle,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryType: deliveryType ?? this.deliveryType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      finalCost: finalCost ?? this.finalCost,
      currency: currency ?? this.currency,
      priority: priority ?? this.priority,
      context: context ?? this.context,
      driverInfo: driverInfo ?? this.driverInfo,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      tracking: tracking ?? this.tracking,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDelivery &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SwaDelivery{id: $id, status: $status, deliveryType: $deliveryType}';
  }
}

/// Informations sur le livreur
@JsonSerializable()
class SwaDeliveryDriverInfo {
  final String id;
  final String name;
  final String phone;
  final String? photo;
  final double? rating;
  final int? deliveriesCount;
  final String? vehicleType;

  const SwaDeliveryDriverInfo({
    required this.id,
    required this.name,
    required this.phone,
    this.photo,
    this.rating,
    this.deliveriesCount,
    this.vehicleType,
  });

  factory SwaDeliveryDriverInfo.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryDriverInfoFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryDriverInfoToJson(this);

  String get displayRating {
    if (rating == null) return '--';
    return rating!.toStringAsFixed(1);
  }

  String get displayDeliveriesCount {
    if (deliveriesCount == null) return '--';
    return deliveriesCount.toString();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryDriverInfo &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Informations sur le véhicule
@JsonSerializable()
class SwaDeliveryVehicleInfo {
  final String id;
  final String type;
  final String? brand;
  final String? model;
  final String? plateNumber;
  final String? color;

  const SwaDeliveryVehicleInfo({
    required this.id,
    required this.type,
    this.brand,
    this.model,
    this.plateNumber,
    this.color,
  });

  factory SwaDeliveryVehicleInfo.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryVehicleInfoFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryVehicleInfoToJson(this);

  String get displayName {
    if (brand != null && model != null) {
      return '$brand $model';
    }
    return type;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryVehicleInfo &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Modèle de statut de livraison
@JsonSerializable()
class SwaDeliveryStatus {
  final String deliveryId;
  final String status;
  final String? currentLocation;
  final String? estimatedDeliveryTime;
  final List<SwaDeliveryCheckpoint> checkpoints;
  final String? lastUpdated;

  const SwaDeliveryStatus({
    required this.deliveryId,
    required this.status,
    this.currentLocation,
    this.estimatedDeliveryTime,
    required this.checkpoints,
    this.lastUpdated,
  });

  factory SwaDeliveryStatus.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryStatusFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryStatusToJson(this);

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
      other is SwaDeliveryStatus &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Point de contrôle de livraison
@JsonSerializable()
class SwaDeliveryCheckpoint {
  final String id;
  final String type;
  final String location;
  final String timestamp;
  final String? description;
  final double? latitude;
  final double? longitude;

  const SwaDeliveryCheckpoint({
    required this.id,
    required this.type,
    required this.location,
    required this.timestamp,
    this.description,
    this.latitude,
    this.longitude,
  });

  factory SwaDeliveryCheckpoint.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryCheckpointFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryCheckpointToJson(this);

  DateTime get timestampDateTime {
    return DateTime.parse(timestamp);
  }

  String get displayType {
    switch (type) {
      case 'pickup':
        return 'Enlèvement';
      case 'transit':
        return 'Transit';
      case 'delivery':
        return 'Livraison';
      default:
        return type;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryCheckpoint &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Informations de suivi de livraison
@JsonSerializable()
class SwaDeliveryTracking {
  final String deliveryId;
  final String currentStatus;
  final String? driverLocation;
  final double? driverLatitude;
  final double? driverLongitude;
  final String? estimatedArrivalTime;
  final double? remainingDistance;
  final int? remainingTime;
  final List<SwaDeliveryCheckpoint> checkpoints;
  final String? lastUpdated;

  const SwaDeliveryTracking({
    required this.deliveryId,
    required this.currentStatus,
    this.driverLocation,
    this.driverLatitude,
    this.driverLongitude,
    this.estimatedArrivalTime,
    this.remainingDistance,
    this.remainingTime,
    required this.checkpoints,
    this.lastUpdated,
  });

  factory SwaDeliveryTracking.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryTrackingFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryTrackingToJson(this);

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryTracking &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Modèle d'annulation de livraison
@JsonSerializable()
class SwaDeliveryCancellation {
  final String deliveryId;
  final String reason;
  final String cancelledAt;
  final String? cancelledBy;
  final double? refundAmount;
  final String? refundStatus;

  const SwaDeliveryCancellation({
    required this.deliveryId,
    required this.reason,
    required this.cancelledAt,
    this.cancelledBy,
    this.refundAmount,
    this.refundStatus,
  });

  factory SwaDeliveryCancellation.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryCancellationFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryCancellationToJson(this);

  DateTime get cancelledAtDateTime {
    return DateTime.parse(cancelledAt);
  }

  String get displayRefundAmount {
    if (refundAmount == null) return '0 XOF';
    return '${refundAmount!.toStringAsFixed(0)} XOF';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryCancellation &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Modèle de calcul de coût de livraison
@JsonSerializable()
class SwaDeliveryCostCalculation {
  final double baseCost;
  final double distanceCost;
  final double priorityCost;
  final double typeCost;
  final double totalCost;
  final String currency;
  final double distance;
  final int estimatedTime;
  final Map<String, dynamic> breakdown;

  const SwaDeliveryCostCalculation({
    required this.baseCost,
    required this.distanceCost,
    required this.priorityCost,
    required this.typeCost,
    required this.totalCost,
    required this.currency,
    required this.distance,
    required this.estimatedTime,
    required this.breakdown,
  });

  factory SwaDeliveryCostCalculation.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryCostCalculationFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryCostCalculationToJson(this);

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryCostCalculation &&
          runtimeType == other.runtimeType &&
          totalCost == other.totalCost;

  @override
  int get hashCode => totalCost.hashCode;
}
