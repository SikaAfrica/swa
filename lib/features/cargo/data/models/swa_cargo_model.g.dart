// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swa_cargo_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SwaCargoTransport _$SwaCargoTransportFromJson(Map<String, dynamic> json) =>
    SwaCargoTransport(
      id: json['id'] as String,
      userId: json['userId'] as String,
      propertyId: json['propertyId'] as String,
      propertyTitle: json['propertyTitle'] as String,
      agentId: json['agentId'] as String,
      agentName: json['agentName'] as String,
      pickupAddress: json['pickupAddress'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
      cargoType: json['cargoType'] as String,
      description: json['description'] as String,
      weight: (json['weight'] as num).toDouble(),
      volume: (json['volume'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      confirmedAt: json['confirmedAt'] as String?,
      loadingStartedAt: json['loadingStartedAt'] as String?,
      inTransitAt: json['inTransitAt'] as String?,
      unloadingStartedAt: json['unloadingStartedAt'] as String?,
      completedAt: json['completedAt'] as String?,
      cancelledAt: json['cancelledAt'] as String?,
      priority: json['priority'] as String?,
      specialInstructions: json['specialInstructions'] as String?,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble(),
      finalCost: (json['finalCost'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
      estimatedValue: (json['estimatedValue'] as num?)?.toDouble(),
      context: json['context'] as Map<String, dynamic>?,
      driverInfo: json['driverInfo'] == null
          ? null
          : SwaCargoDriverInfo.fromJson(
              json['driverInfo'] as Map<String, dynamic>),
      vehicleInfo: json['vehicleInfo'] == null
          ? null
          : SwaCargoVehicleInfo.fromJson(
              json['vehicleInfo'] as Map<String, dynamic>),
      tracking: json['tracking'] == null
          ? null
          : SwaCargoTracking.fromJson(json['tracking'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwaCargoTransportToJson(SwaCargoTransport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'propertyId': instance.propertyId,
      'propertyTitle': instance.propertyTitle,
      'agentId': instance.agentId,
      'agentName': instance.agentName,
      'pickupAddress': instance.pickupAddress,
      'deliveryAddress': instance.deliveryAddress,
      'cargoType': instance.cargoType,
      'description': instance.description,
      'weight': instance.weight,
      'volume': instance.volume,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'confirmedAt': instance.confirmedAt,
      'loadingStartedAt': instance.loadingStartedAt,
      'inTransitAt': instance.inTransitAt,
      'unloadingStartedAt': instance.unloadingStartedAt,
      'completedAt': instance.completedAt,
      'cancelledAt': instance.cancelledAt,
      'priority': instance.priority,
      'specialInstructions': instance.specialInstructions,
      'estimatedCost': instance.estimatedCost,
      'finalCost': instance.finalCost,
      'currency': instance.currency,
      'estimatedValue': instance.estimatedValue,
      'context': instance.context,
      'driverInfo': instance.driverInfo,
      'vehicleInfo': instance.vehicleInfo,
      'tracking': instance.tracking,
    };

SwaCargoDriverInfo _$SwaCargoDriverInfoFromJson(Map<String, dynamic> json) =>
    SwaCargoDriverInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      photo: json['photo'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      transportsCount: (json['transportsCount'] as num?)?.toInt(),
      licenseNumber: json['licenseNumber'] as String?,
      experience: json['experience'] as String?,
      certifications: (json['certifications'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      languages: json['languages'] as String?,
    );

Map<String, dynamic> _$SwaCargoDriverInfoToJson(SwaCargoDriverInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'photo': instance.photo,
      'rating': instance.rating,
      'transportsCount': instance.transportsCount,
      'licenseNumber': instance.licenseNumber,
      'experience': instance.experience,
      'certifications': instance.certifications,
      'languages': instance.languages,
    };

SwaCargoVehicleInfo _$SwaCargoVehicleInfoFromJson(Map<String, dynamic> json) =>
    SwaCargoVehicleInfo(
      id: json['id'] as String,
      type: json['type'] as String,
      brand: json['brand'] as String,
      model: json['model'] as String,
      plateNumber: json['plateNumber'] as String,
      color: json['color'] as String?,
      capacity: (json['capacity'] as num?)?.toDouble(),
      capacityUnit: json['capacityUnit'] as String?,
      maxWeight: (json['maxWeight'] as num?)?.toDouble(),
      maxVolume: (json['maxVolume'] as num?)?.toDouble(),
      manufactureYear: (json['manufactureYear'] as num?)?.toInt(),
      insuranceNumber: json['insuranceNumber'] as String?,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$SwaCargoVehicleInfoToJson(
        SwaCargoVehicleInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'brand': instance.brand,
      'model': instance.model,
      'plateNumber': instance.plateNumber,
      'color': instance.color,
      'capacity': instance.capacity,
      'capacityUnit': instance.capacityUnit,
      'maxWeight': instance.maxWeight,
      'maxVolume': instance.maxVolume,
      'manufactureYear': instance.manufactureYear,
      'insuranceNumber': instance.insuranceNumber,
      'features': instance.features,
    };

SwaCargoTransportStatus _$SwaCargoTransportStatusFromJson(
        Map<String, dynamic> json) =>
    SwaCargoTransportStatus(
      transportId: json['transportId'] as String,
      status: json['status'] as String,
      currentLocation: json['currentLocation'] as String?,
      estimatedDeliveryTime: json['estimatedDeliveryTime'] as String?,
      checkpoints: (json['checkpoints'] as List<dynamic>)
          .map((e) => SwaCargoCheckpoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] as String?,
      progress:
          SwaCargoProgress.fromJson(json['progress'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwaCargoTransportStatusToJson(
        SwaCargoTransportStatus instance) =>
    <String, dynamic>{
      'transportId': instance.transportId,
      'status': instance.status,
      'currentLocation': instance.currentLocation,
      'estimatedDeliveryTime': instance.estimatedDeliveryTime,
      'checkpoints': instance.checkpoints,
      'lastUpdated': instance.lastUpdated,
      'progress': instance.progress,
    };

SwaCargoProgress _$SwaCargoProgressFromJson(Map<String, dynamic> json) =>
    SwaCargoProgress(
      percentage: (json['percentage'] as num).toDouble(),
      currentStep: json['currentStep'] as String,
      completedSteps: (json['completedSteps'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      remainingSteps: (json['remainingSteps'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      estimatedCompletionTime: json['estimatedCompletionTime'] as String?,
      metrics: json['metrics'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaCargoProgressToJson(SwaCargoProgress instance) =>
    <String, dynamic>{
      'percentage': instance.percentage,
      'currentStep': instance.currentStep,
      'completedSteps': instance.completedSteps,
      'remainingSteps': instance.remainingSteps,
      'estimatedCompletionTime': instance.estimatedCompletionTime,
      'metrics': instance.metrics,
    };

SwaCargoCheckpoint _$SwaCargoCheckpointFromJson(Map<String, dynamic> json) =>
    SwaCargoCheckpoint(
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

Map<String, dynamic> _$SwaCargoCheckpointToJson(SwaCargoCheckpoint instance) =>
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

SwaCargoTracking _$SwaCargoTrackingFromJson(Map<String, dynamic> json) =>
    SwaCargoTracking(
      transportId: json['transportId'] as String,
      currentStatus: json['currentStatus'] as String,
      driverLocation: json['driverLocation'] as String?,
      driverLatitude: (json['driverLatitude'] as num?)?.toDouble(),
      driverLongitude: (json['driverLongitude'] as num?)?.toDouble(),
      estimatedArrivalTime: json['estimatedArrivalTime'] as String?,
      remainingDistance: (json['remainingDistance'] as num?)?.toDouble(),
      remainingTime: (json['remainingTime'] as num?)?.toInt(),
      checkpoints: (json['checkpoints'] as List<dynamic>)
          .map((e) => SwaCargoCheckpoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['lastUpdated'] as String?,
      sensorData: json['sensorData'] == null
          ? null
          : SwaCargoSensorData.fromJson(
              json['sensorData'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SwaCargoTrackingToJson(SwaCargoTracking instance) =>
    <String, dynamic>{
      'transportId': instance.transportId,
      'currentStatus': instance.currentStatus,
      'driverLocation': instance.driverLocation,
      'driverLatitude': instance.driverLatitude,
      'driverLongitude': instance.driverLongitude,
      'estimatedArrivalTime': instance.estimatedArrivalTime,
      'remainingDistance': instance.remainingDistance,
      'remainingTime': instance.remainingTime,
      'checkpoints': instance.checkpoints,
      'lastUpdated': instance.lastUpdated,
      'sensorData': instance.sensorData,
    };

SwaCargoSensorData _$SwaCargoSensorDataFromJson(Map<String, dynamic> json) =>
    SwaCargoSensorData(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      pressure: (json['pressure'] as num?)?.toDouble(),
      doorOpen: json['doorOpen'] as bool?,
      engineOn: json['engineOn'] as bool?,
      fuelLevel: (json['fuelLevel'] as num?)?.toDouble(),
      batteryLevel: (json['batteryLevel'] as num?)?.toDouble(),
      speed: (json['speed'] as num?)?.toDouble(),
      lastUpdated: json['lastUpdated'] as String?,
      additionalSensors: json['additionalSensors'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaCargoSensorDataToJson(SwaCargoSensorData instance) =>
    <String, dynamic>{
      'temperature': instance.temperature,
      'humidity': instance.humidity,
      'pressure': instance.pressure,
      'doorOpen': instance.doorOpen,
      'engineOn': instance.engineOn,
      'fuelLevel': instance.fuelLevel,
      'batteryLevel': instance.batteryLevel,
      'speed': instance.speed,
      'lastUpdated': instance.lastUpdated,
      'additionalSensors': instance.additionalSensors,
    };

SwaCargoCancellation _$SwaCargoCancellationFromJson(
        Map<String, dynamic> json) =>
    SwaCargoCancellation(
      transportId: json['transportId'] as String,
      reason: json['reason'] as String,
      cancelledAt: json['cancelledAt'] as String,
      cancelledBy: json['cancelledBy'] as String?,
      refundAmount: (json['refundAmount'] as num?)?.toDouble(),
      refundStatus: json['refundStatus'] as String?,
      cancellationFee: (json['cancellationFee'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$SwaCargoCancellationToJson(
        SwaCargoCancellation instance) =>
    <String, dynamic>{
      'transportId': instance.transportId,
      'reason': instance.reason,
      'cancelledAt': instance.cancelledAt,
      'cancelledBy': instance.cancelledBy,
      'refundAmount': instance.refundAmount,
      'refundStatus': instance.refundStatus,
      'cancellationFee': instance.cancellationFee,
    };

SwaCargoCostCalculation _$SwaCargoCostCalculationFromJson(
        Map<String, dynamic> json) =>
    SwaCargoCostCalculation(
      baseCost: (json['baseCost'] as num).toDouble(),
      distanceCost: (json['distanceCost'] as num).toDouble(),
      weightCost: (json['weightCost'] as num).toDouble(),
      volumeCost: (json['volumeCost'] as num).toDouble(),
      priorityCost: (json['priorityCost'] as num).toDouble(),
      typeCost: (json['typeCost'] as num).toDouble(),
      totalCost: (json['totalCost'] as num).toDouble(),
      currency: json['currency'] as String,
      distance: (json['distance'] as num).toDouble(),
      estimatedTime: (json['estimatedTime'] as num).toInt(),
      breakdown: json['breakdown'] as Map<String, dynamic>,
      insuranceCost: (json['insuranceCost'] as num?)?.toDouble(),
      carbonOffsetCost: (json['carbonOffsetCost'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$SwaCargoCostCalculationToJson(
        SwaCargoCostCalculation instance) =>
    <String, dynamic>{
      'baseCost': instance.baseCost,
      'distanceCost': instance.distanceCost,
      'weightCost': instance.weightCost,
      'volumeCost': instance.volumeCost,
      'priorityCost': instance.priorityCost,
      'typeCost': instance.typeCost,
      'totalCost': instance.totalCost,
      'currency': instance.currency,
      'distance': instance.distance,
      'estimatedTime': instance.estimatedTime,
      'breakdown': instance.breakdown,
      'insuranceCost': instance.insuranceCost,
      'carbonOffsetCost': instance.carbonOffsetCost,
    };
