/// Entité de livraison SWA
class SwaDeliveryEntity {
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
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime? cancelledAt;
  final String? deliveryInstructions;
  final double? estimatedCost;
  final double? finalCost;
  final String? currency;
  final String? priority;
  final Map<String, dynamic>? context;

  const SwaDeliveryEntity({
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
  });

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

  bool get isActive => ['pending', 'confirmed', 'picked_up', 'in_transit'].contains(status);

  bool get isCompleted => ['delivered', 'cancelled', 'failed'].contains(status);

  bool get canCancel => ['pending', 'confirmed'].contains(status);

  bool get canTrack => ['confirmed', 'picked_up', 'in_transit'].contains(status);

  String get displayCost {
    final cost = finalCost ?? estimatedCost;
    if (cost == null) return '--';
    return '${cost.toStringAsFixed(0)} ${currency ?? 'XOF'}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Entité de suivi de livraison SWA
class SwaDeliveryTrackingEntity {
  final String deliveryId;
  final String currentStatus;
  final String? driverLocation;
  final double? driverLatitude;
  final double? driverLongitude;
  final String? estimatedArrivalTime;
  final double? remainingDistance;
  final int? remainingTime;
  final DateTime lastUpdated;

  const SwaDeliveryTrackingEntity({
    required this.deliveryId,
    required this.currentStatus,
    this.driverLocation,
    this.driverLatitude,
    this.driverLongitude,
    this.estimatedArrivalTime,
    this.remainingDistance,
    this.remainingTime,
    required this.lastUpdated,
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryTrackingEntity &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Entité de calcul de coût de livraison SWA
class SwaDeliveryCostCalculationEntity {
  final double baseCost;
  final double distanceCost;
  final double priorityCost;
  final double typeCost;
  final double totalCost;
  final String currency;
  final double distance;
  final int estimatedTime;

  const SwaDeliveryCostCalculationEntity({
    required this.baseCost,
    required this.distanceCost,
    required this.priorityCost,
    required this.typeCost,
    required this.totalCost,
    required this.currency,
    required this.distance,
    required this.estimatedTime,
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

  Duration get estimatedDuration {
    return Duration(minutes: estimatedTime);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryCostCalculationEntity &&
          runtimeType == other.runtimeType &&
          totalCost == other.totalCost;

  @override
  int get hashCode => totalCost.hashCode;
}
