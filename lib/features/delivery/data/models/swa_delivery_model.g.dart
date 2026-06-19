// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swa_delivery_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SwaDelivery _$SwaDeliveryFromJson(Map<String, dynamic> json) => SwaDelivery(
      id: json['id'] as String,
      userId: json['userId'] as String,
      propertyId: json['propertyId'] as String,
      propertyTitle: json['propertyTitle'] as String,
      agentId: json['agentId'] as String,
      agentName: json['agentName'] as String,
      pickupAddress: json['pickupAddress'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
      deliveryType: json['deliveryType'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      confirmedAt: json['confirmedAt'] as String?,
      pickedUpAt: json['pickedUpAt'] as String?,
      deliveredAt: json['deliveredAt'] as String?,
      cancelledAt: json['cancelledAt'] as String?,
      deliveryInstructions: json['deliveryInstructions'] as String?,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      finalCost: (json['finalCost'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
      priority: json['priority'] as String?,
      context: json['context'] as Map<String, dynamic>?,
      driverInfo: json['driverInfo'] == null
          ? null
          : SwaDeliveryDriverInfo.fromJson(
              json['driverInfo'] as Map<String, dynamic>),
      vehicleInfo: json['vehicleInfo'] == null
          ? null
          : SwaDeliveryVehicleInfo.fromJson(
              json['vehicleInfo'] as Map<String, dynamic>),
      tracking: json['tracking'] == null
          ? null
          : SwaDeliveryTracking.fromJson(
              json['tracking'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwaDeliveryToJson(SwaDelivery instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'propertyId': instance.propertyId,
      'propertyTitle': instance.propertyTitle,
      'agentId': instance.agentId,
      'agentName': instance.agentName,
      'pickupAddress': instance.pickupAddress,
      'deliveryAddress': instance.deliveryAddress,
      'deliveryType': instance.deliveryType,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'confirmedAt': instance.confirmedAt,
      'pickedUpAt': instance.pickedUpAt,
      'deliveredAt': instance.deliveredAt,
      'cancelledAt': instance.cancelledAt,
      'deliveryInstructions': instance.deliveryInstructions,
      'estimatedCost': instance.estimatedCost,
      'finalCost': instance.finalCost,
      'currency': instance.currency,
      'priority': instance.priority,
      'context': instance.context,
      'driverInfo': instance.driverInfo,
      'vehicleInfo': instance.vehicleInfo,
      'tracking': instance.tracking,
    };

SwaDeliveryDriverInfo _$SwaDeliveryDriverInfoFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryDriverInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      photo: json['photo'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      deliveriesCount: (json['deliveriesCount'] as num?)?.toInt(),
      vehicleType: json['vehicleType'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryDriverInfoToJson(
        SwaDeliveryDriverInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'photo': instance.photo,
      'rating': instance.rating,
      'deliveriesCount': instance.deliveriesCount,
      'vehicleType': instance.vehicleType,
    };

SwaDeliveryVehicleInfo _$SwaDeliveryVehicleInfoFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryVehicleInfo(
      id: json['id'] as String,
      type: json['type'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      plateNumber: json['plateNumber'] as String?,
      color: json['color'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryVehicleInfoToJson(
        SwaDeliveryVehicleInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'brand': instance.brand,
      'model': instance.model,
      'plateNumber': instance.plateNumber,
      'color': instance.color,
    };

SwaDeliveryStatus _$SwaDeliveryStatusFromJson(Map<String, dynamic> json) =>
    SwaDeliveryStatus(
      deliveryId: json['deliveryId'] as String,
      status: json['status'] as String,
      currentLocation: json['currentLocation'] as String?,
      estimatedDeliveryTime: json['estimatedDeliveryTime'] as String?,
      checkpoints: (json['checkpoints'] as List<dynamic>)
          .map((e) => SwaDeliveryCheckpoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryStatusToJson(SwaDeliveryStatus instance) =>
    <String, dynamic>{
      'deliveryId': instance.deliveryId,
      'status': instance.status,
      'currentLocation': instance.currentLocation,
      'estimatedDeliveryTime': instance.estimatedDeliveryTime,
      'checkpoints': instance.checkpoints,
      'lastUpdated': instance.lastUpdated,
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
    };

SwaDeliveryTracking _$SwaDeliveryTrackingFromJson(Map<String, dynamic> json) =>
    SwaDeliveryTracking(
      deliveryId: json['deliveryId'] as String,
      currentStatus: json['currentStatus'] as String,
      driverLocation: json['driverLocation'] as String?,
      driverLatitude: (json['driverLatitude'] as num?)?.toDouble(),
      driverLongitude: (json['driverLongitude'] as num?)?.toDouble(),
      estimatedArrivalTime: json['estimatedArrivalTime'] as String?,
      remainingDistance: (json['remainingDistance'] as num?)?.toDouble(),
      remainingTime: (json['remainingTime'] as num?)?.toInt(),
      checkpoints: (json['checkpoints'] as List<dynamic>)
          .map((e) => SwaDeliveryCheckpoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryTrackingToJson(
        SwaDeliveryTracking instance) =>
    <String, dynamic>{
      'deliveryId': instance.deliveryId,
      'currentStatus': instance.currentStatus,
      'driverLocation': instance.driverLocation,
      'driverLatitude': instance.driverLatitude,
      'driverLongitude': instance.driverLongitude,
      'estimatedArrivalTime': instance.estimatedArrivalTime,
      'remainingDistance': instance.remainingDistance,
      'remainingTime': instance.remainingTime,
      'checkpoints': instance.checkpoints,
      'lastUpdated': instance.lastUpdated,
    };

SwaDeliveryCancellation _$SwaDeliveryCancellationFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryCancellation(
      deliveryId: json['deliveryId'] as String,
      reason: json['reason'] as String,
      cancelledAt: json['cancelledAt'] as String,
      cancelledBy: json['cancelledBy'] as String?,
      refundAmount: (json['refundAmount'] as num?)?.toDouble(),
      refundStatus: json['refundStatus'] as String?,
    );

Map<String, dynamic> _$SwaDeliveryCancellationToJson(
        SwaDeliveryCancellation instance) =>
    <String, dynamic>{
      'deliveryId': instance.deliveryId,
      'reason': instance.reason,
      'cancelledAt': instance.cancelledAt,
      'cancelledBy': instance.cancelledBy,
      'refundAmount': instance.refundAmount,
      'refundStatus': instance.refundStatus,
    };

SwaDeliveryCostCalculation _$SwaDeliveryCostCalculationFromJson(
        Map<String, dynamic> json) =>
    SwaDeliveryCostCalculation(
      baseCost: (json['baseCost'] as num).toDouble(),
      distanceCost: (json['distanceCost'] as num).toDouble(),
      priorityCost: (json['priorityCost'] as num).toDouble(),
      typeCost: (json['typeCost'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      currency: json['currency'] as String,
      distance: (json['distance'] as num).toDouble(),
      estimatedTime: (json['estimatedTime'] as num).toInt(),
      breakdown: json['breakdown'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$SwaDeliveryCostCalculationToJson(
        SwaDeliveryCostCalculation instance) =>
    <String, dynamic>{
      'baseCost': instance.baseCost,
      'distanceCost': instance.distanceCost,
      'priorityCost': instance.priorityCost,
      'typeCost': instance.typeCost,
      'totalCost': instance.totalCost,
      'currency': instance.currency,
      'distance': instance.distance,
      'estimatedTime': instance.estimatedTime,
      'breakdown': instance.breakdown,
    };
