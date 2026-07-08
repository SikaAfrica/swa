import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/config/swa_environment.dart';
import '../../data/datasources/swa_cargo_remote_datasource.dart';
import '../../data/repositories/swa_cargo_repository.dart';
import '../../data/models/swa_cargo_model.dart';

/// Provider pour Dio
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: SwaAppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
    },
  ));
  return dio;
});

/// Provider pour la source de données distante des transports cargo
final swaCargoRemoteDataSourceProvider = Provider<SwaCargoRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return SwaCargoRemoteDataSource(dio: dio);
});

/// Provider pour le repository des transports cargo
final swaCargoRepositoryProvider = Provider<SwaCargoRepository>((ref) {
  final remoteDataSource = ref.watch(swaCargoRemoteDataSourceProvider);
  return SwaCargoRepository(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider pour les transports cargo actifs
final activeCargoTransportsProvider = FutureProvider.autoDispose<List<SwaCargoTransport>>((ref) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.getActiveCargoTransports();
});

/// Provider pour l'historique des transports cargo
final cargoTransportHistoryProvider = FutureProvider.autoDispose.family<List<SwaCargoTransport>, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.getCargoTransportHistory(
    page: params['page'] ?? 1,
    limit: params['limit'] ?? 20,
    status: params['status'],
  );
});

/// Provider pour le calcul du coût de transport cargo
final cargoCostCalculationProvider = FutureProvider.family<SwaCargoCostCalculation, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.calculateCargoTransportCost(
    pickupAddress: params['pickup_address'],
    deliveryAddress: params['delivery_address'],
    weight: params['weight'] ?? 0.0,
    volume: params['volume'] ?? 0.0,
    cargoType: params['cargo_type'] ?? 'furniture',
    priority: params['priority'] ?? 'normal',
    estimatedValue: params['estimated_value'] ?? 0.0,
  );
});

/// Provider pour la création d'un transport cargo
final createCargoTransportProvider = FutureProvider.family<SwaCargoTransport, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.createPropertyCargoTransport(
    propertyId: params['property_id'],
    pickupAddress: params['pickup_address'],
    deliveryAddress: params['delivery_address'],
    cargoType: params['cargo_type'] ?? 'furniture',
    description: params['description'],
    weight: params['weight'] ?? 0.0,
    volume: params['volume'] ?? 0.0,
    priority: params['priority'] ?? 'normal',
    specialInstructions: params['special_instructions'],
    estimatedValue: params['estimated_value'] ?? 0.0,
  );
});

/// Provider pour le suivi d'un transport cargo
final trackCargoTransportProvider = FutureProvider.family<SwaCargoTracking, String>((ref, transportId) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.trackCargoTransport(transportId);
});

/// Provider pour l'annulation d'un transport cargo
final cancelCargoTransportProvider = FutureProvider.family<SwaCargoCancellation, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(swaCargoRepositoryProvider);
  return repository.cancelCargoTransport(
    transportId: params['transport_id'],
    reason: params['reason'],
  );
});
