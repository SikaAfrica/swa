// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swa_delivery_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SwaDeliveryStatusDetail _$SwaDeliveryStatusDetailFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryStatusDetail(
      deliveryId: json['deliveryId'] as String,
      status: json['status'] as String,
      currentLocation: json['currentLocation'] as String?,
      estimatedDeliveryTime: json['estimatedDeliveryTime'] as String?,
      checkpoints: (json['checkpoints'] as List<dynamic>)
          .map((e) => SwaDeliveryCheckpoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] as String?,
      progress: SwaDeliveryProgress.fromJson(
          json['progress'] as Map<String, dynamic>),
      timeline: SwaDeliveryTimeline.fromJson(
          json['timeline'] as Map<String, dynamic>),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaDeliveryStatusDetailToJson(
        SwaDeliveryStatusDetail instance) =>
    <String, dynamic>{
      'deliveryId': instance.deliveryId,
      'status': instance.status,
      'currentLocation': instance.currentLocation,
      'estimatedDeliveryTime': instance.estimatedDeliveryTime,
      'checkpoints': instance.checkpoints,
      'lastUpdated': instance.lastUpdated,
      'progress': instance.progress,
      'timeline': instance.timeline,
      'metadata': instance.metadata,
    };

SwaDeliveryProgress _$SwaDeliveryProgressFromJson(Map<String, dynamic> json) =>
    SwaDeliveryProgress(
      percentage: (json['percentage'] as num).toDouble(),
      currentStep: json['currentStep'] as String,
      completedSteps: (json['completedSteps'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      remainingSteps: (json['remainingSteps'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      estimatedCompletionTime: json['estimatedCompletionTime'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryProgressToJson(
        SwaDeliveryProgress instance) =>
    <String, dynamic>{
      'percentage': instance.percentage,
      'currentStep': instance.currentStep,
      'completedSteps': instance.completedSteps,
      'remainingSteps': instance.remainingSteps,
      'estimatedCompletionTime': instance.estimatedCompletionTime,
    };

SwaDeliveryTimeline _$SwaDeliveryTimelineFromJson(Map<String, dynamic> json) =>
    SwaDeliveryTimeline(
      events: (json['events'] as List<dynamic>)
          .map((e) =>
              SwaDeliveryTimelineEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextEventTime: json['nextEventTime'] as String?,
      nextEventDescription: json['nextEventDescription'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryTimelineToJson(
        SwaDeliveryTimeline instance) =>
    <String, dynamic>{
      'events': instance.events,
      'nextEventTime': instance.nextEventTime,
      'nextEventDescription': instance.nextEventDescription,
    };

SwaDeliveryTimelineEvent _$SwaDeliveryTimelineEventFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryTimelineEvent(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      timestamp: json['timestamp'] as String,
      location: json['location'] as String?,
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaDeliveryTimelineEventToJson(
        SwaDeliveryTimelineEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'timestamp': instance.timestamp,
      'location': instance.location,
      'data': instance.data,
    };

SwaDeliveryCheckpoint _$SwaDeliveryCheckpointFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryCheckpoint(
      id: json['id'] as String,
      type: json['type'] as String,
      location: json['location'] as String,
      timestamp: json['timestamp'] as String,
      description: json['description'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      photoUrl: json['photoUrl'] as String?,
      signatureUrl: json['signatureUrl'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaDeliveryCheckpointToJson(
        SwaDeliveryCheckpoint instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'location': instance.location,
      'timestamp': instance.timestamp,
      'description': instance.description,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'photoUrl': instance.photoUrl,
      'signatureUrl': instance.signatureUrl,
      'metadata': instance.metadata,
    };

SwaDeliveryRealTimeTracking _$SwaDeliveryRealTimeTrackingFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryRealTimeTracking(
      deliveryId: json['deliveryId'] as String,
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String,
      driverPhone: json['driverPhone'] as String,
      driverPhoto: json['driverPhoto'] as String?,
      driverLatitude: (json['driverLatitude'] as num).toDouble(),
      driverLongitude: (json['driverLongitude'] as num).toDouble(),
      lastUpdated: json['lastUpdated'] as String,
      speed: (json['speed'] as num).toDouble(),
      heading: json['heading'] as String,
      isMoving: json['isMoving'] as bool,
      batteryLevel: (json['batteryLevel'] as num).toDouble(),
      vehicleType: json['vehicleType'] as String?,
      vehiclePlate: json['vehiclePlate'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryRealTimeTrackingToJson(
        SwaDeliveryRealTimeTracking instance) =>
    <String, dynamic>{
      'deliveryId': instance.deliveryId,
      'driverId': instance.driverId,
      'driverName': instance.driverName,
      'driverPhone': instance.driverPhone,
      'driverPhoto': instance.driverPhoto,
      'driverLatitude': instance.driverLatitude,
      'driverLongitude': instance.driverLongitude,
      'lastUpdated': instance.lastUpdated,
      'speed': instance.speed,
      'heading': instance.heading,
      'isMoving': instance.isMoving,
      'batteryLevel': instance.batteryLevel,
      'vehicleType': instance.vehicleType,
      'vehiclePlate': instance.vehiclePlate,
    };

SwaDeliveryAlert _$SwaDeliveryAlertFromJson(Map<String, dynamic> json) =>
    SwaDeliveryAlert(
      id: json['id'] as String,
      deliveryId: json['deliveryId'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      severity: json['severity'] as String,
      timestamp: json['timestamp'] as String,
      isRead: json['isRead'] as bool,
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaDeliveryAlertToJson(SwaDeliveryAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deliveryId': instance.deliveryId,
      'type': instance.type,
      'title': instance.title,
      'message': instance.message,
      'severity': instance.severity,
      'timestamp': instance.timestamp,
      'isRead': instance.isRead,
      'data': instance.data,
    };
