import 'package:json_annotation/json_annotation.dart';

part 'swa_delivery_status_model.g.dart';

/// Modèle de statut détaillé de livraison pour SWA
@JsonSerializable()
class SwaDeliveryStatusDetail {
  final String deliveryId;
  final String status;
  final String? currentLocation;
  final String? estimatedDeliveryTime;
  final List<SwaDeliveryCheckpoint> checkpoints;
  final String? lastUpdated;
  final SwaDeliveryProgress progress;
  final SwaDeliveryTimeline timeline;
  final Map<String, dynamic>? metadata;

  const SwaDeliveryStatusDetail({
    required this.deliveryId,
    required this.status,
    this.currentLocation,
    this.estimatedDeliveryTime,
    required this.checkpoints,
    this.lastUpdated,
    required this.progress,
    required this.timeline,
    this.metadata,
  });

  factory SwaDeliveryStatusDetail.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryStatusDetailFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryStatusDetailToJson(this);

  DateTime? get lastUpdatedDateTime {
    if (lastUpdated == null) return null;
    return DateTime.parse(lastUpdated!);
  }

  DateTime? get estimatedDeliveryDateTime {
    if (estimatedDeliveryTime == null) return null;
    return DateTime.parse(estimatedDeliveryTime!);
  }

  /// Obtenir le statut affiché
  String get displayStatus {
    switch (status) {
      case 'pending':
        return 'En attente de confirmation';
      case 'confirmed':
        return 'Livraison confirmée';
      case 'picked_up':
        return 'Colis enlevé';
      case 'in_transit':
        return 'En cours de livraison';
      case 'delivered':
        return 'Livré avec succès';
      case 'cancelled':
        return 'Livraison annulée';
      case 'failed':
        return 'Échec de livraison';
      default:
        return status;
    }
  }

  /// Obtenir la couleur du statut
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

  /// Vérifier si la livraison est active
  bool get isActive => ['pending', 'confirmed', 'picked_up', 'in_transit'].contains(status);

  /// Vérifier si la livraison est terminée
  bool get isCompleted => ['delivered', 'cancelled', 'failed'].contains(status);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryStatusDetail &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Progression de livraison
@JsonSerializable()
class SwaDeliveryProgress {
  final double percentage;
  final String currentStep;
  final List<String> completedSteps;
  final List<String> remainingSteps;
  final String? estimatedCompletionTime;

  const SwaDeliveryProgress({
    required this.percentage,
    required this.currentStep,
    required this.completedSteps,
    required this.remainingSteps,
    this.estimatedCompletionTime,
  });

  factory SwaDeliveryProgress.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryProgressFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryProgressToJson(this);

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
      other is SwaDeliveryProgress &&
          runtimeType == other.runtimeType &&
          percentage == other.percentage;

  @override
  int get hashCode => percentage.hashCode;
}

/// Timeline de livraison
@JsonSerializable()
class SwaDeliveryTimeline {
  final List<SwaDeliveryTimelineEvent> events;
  final String? nextEventTime;
  final String? nextEventDescription;

  const SwaDeliveryTimeline({
    required this.events,
    this.nextEventTime,
    this.nextEventDescription,
  });

  factory SwaDeliveryTimeline.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryTimelineFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryTimelineToJson(this);

  DateTime? get nextEventDateTime {
    if (nextEventTime == null) return null;
    return DateTime.parse(nextEventTime!);
  }

  /// Obtenir le dernier événement
  SwaDeliveryTimelineEvent? get lastEvent {
    if (events.isEmpty) return null;
    return events.reduce((a, b) => 
        DateTime.parse(a.timestamp).isAfter(DateTime.parse(b.timestamp)) ? a : b
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryTimeline &&
          runtimeType == other.runtimeType &&
          events.length == other.events.length;

  @override
  int get hashCode => events.hashCode;
}

/// Événement de timeline
@JsonSerializable()
class SwaDeliveryTimelineEvent {
  final String id;
  final String type;
  final String title;
  final String? description;
  final String timestamp;
  final String? location;
  final Map<String, dynamic>? data;

  const SwaDeliveryTimelineEvent({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    required this.timestamp,
    this.location,
    this.data,
  });

  factory SwaDeliveryTimelineEvent.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryTimelineEventFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryTimelineEventToJson(this);

  DateTime get timestampDateTime {
    return DateTime.parse(timestamp);
  }

  String get displayTimestamp {
    final time = timestampDateTime;
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return 'À l\'instant';
    } else if (diff.inHours < 1) {
      return 'Il y a ${diff.inMinutes} min';
    } else if (diff.inDays < 1) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays}j';
    } else {
      return '${time.day}/${time.month}/${time.year}';
    }
  }

  String get displayType {
    switch (type) {
      case 'created':
        return 'Création';
      case 'confirmed':
        return 'Confirmation';
      case 'picked_up':
        return 'Enlèvement';
      case 'in_transit':
        return 'Transit';
      case 'delivered':
        return 'Livraison';
      case 'cancelled':
        return 'Annulation';
      case 'failed':
        return 'Échec';
      default:
        return type;
    }
  }

  /// Obtenir l'icône pour le type d'événement
  String get icon {
    switch (type) {
      case 'created':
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
        return 'info';
    }
  }

  /// Obtenir la couleur pour le type d'événement
  String get color {
    switch (type) {
      case 'created':
        return '#9E9E9E'; // Gris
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryTimelineEvent &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Point de contrôle amélioré
@JsonSerializable()
class SwaDeliveryCheckpoint {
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

  const SwaDeliveryCheckpoint({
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
      other is SwaDeliveryCheckpoint &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Informations de suivi en temps réel
@JsonSerializable()
class SwaDeliveryRealTimeTracking {
  final String deliveryId;
  final String driverId;
  final String driverName;
  final String driverPhone;
  final String? driverPhoto;
  final double driverLatitude;
  final double driverLongitude;
  final String lastUpdated;
  final double speed;
  final String heading;
  final bool isMoving;
  final double batteryLevel;
  final String? vehicleType;
  final String? vehiclePlate;

  const SwaDeliveryRealTimeTracking({
    required this.deliveryId,
    required this.driverId,
    required this.driverName,
    required this.driverPhone,
    this.driverPhoto,
    required this.driverLatitude,
    required this.driverLongitude,
    required this.lastUpdated,
    required this.speed,
    required this.heading,
    required this.isMoving,
    required this.batteryLevel,
    this.vehicleType,
    this.vehiclePlate,
  });

  factory SwaDeliveryRealTimeTracking.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryRealTimeTrackingFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryRealTimeTrackingToJson(this);

  DateTime get lastUpdatedDateTime {
    return DateTime.parse(lastUpdated);
  }

  String get displaySpeed {
    return '${speed.toStringAsFixed(1)} km/h';
  }

  String get displayBatteryLevel {
    return '${(batteryLevel * 100).round()}%';
  }

  String get displayHeading {
    switch (heading.toLowerCase()) {
      case 'n':
        return 'Nord';
      case 'ne':
        return 'Nord-Est';
      case 'e':
        return 'Est';
      case 'se':
        return 'Sud-Est';
      case 's':
        return 'Sud';
      case 'sw':
        return 'Sud-Ouest';
      case 'w':
        return 'Ouest';
      case 'nw':
        return 'Nord-Ouest';
      default:
        return heading;
    }
  }

  bool get hasLowBattery => batteryLevel < 0.2;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryRealTimeTracking &&
          runtimeType == other.runtimeType &&
          deliveryId == other.deliveryId;

  @override
  int get hashCode => deliveryId.hashCode;
}

/// Alertes de livraison
@JsonSerializable()
class SwaDeliveryAlert {
  final String id;
  final String deliveryId;
  final String type;
  final String title;
  final String message;
  final String severity;
  final String timestamp;
  final bool isRead;
  final Map<String, dynamic>? data;

  const SwaDeliveryAlert({
    required this.id,
    required this.deliveryId,
    required this.type,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
    required this.isRead,
    this.data,
  });

  factory SwaDeliveryAlert.fromJson(Map<String, dynamic> json) =>
      _$SwaDeliveryAlertFromJson(json);

  Map<String, dynamic> toJson() => _$SwaDeliveryAlertToJson(this);

  DateTime get timestampDateTime {
    return DateTime.parse(timestamp);
  }

  String get displaySeverity {
    switch (severity) {
      case 'low':
        return 'Faible';
      case 'medium':
        return 'Moyenne';
      case 'high':
        return 'Élevée';
      case 'critical':
        return 'Critique';
      default:
        return severity;
    }
  }

  String get displayType {
    switch (type) {
      case 'delay':
        return 'Retard';
      case 'issue':
        return 'Problème';
      case 'success':
        return 'Succès';
      case 'reminder':
        return 'Rappel';
      default:
        return type;
    }
  }

  String get severityColor {
    switch (severity) {
      case 'low':
        return '#4CAF50'; // Vert
      case 'medium':
        return '#FF9800'; // Orange
      case 'high':
        return '#F44336'; // Rouge
      case 'critical':
        return '#D32F2F'; // Rouge foncé
      default:
        return '#9E9E9E'; // Gris
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaDeliveryAlert &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
