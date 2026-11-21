import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../data/datasources/swa_delivery_remote_datasource.dart';
import '../../data/repositories/swa_delivery_repository.dart';
import '../../data/models/swa_delivery_model.dart';

/// Provider pour la source de données distante des livraisons
final deliveryRemoteDataSourceProvider = Provider<SwaDeliveryRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return SwaDeliveryRemoteDataSource(dio: dio);
});

/// Provider pour le repository des livraisons
final deliveryRepositoryProvider = Provider<SwaDeliveryRepository>((ref) {
  final remoteDataSource = ref.watch(deliveryRemoteDataSourceProvider);
  return SwaDeliveryRepository(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider pour les livraisons actives
final activeDeliveriesProvider = FutureProvider<List<SwaDelivery>>((ref) async {
  final repository = ref.watch(deliveryRepositoryProvider);
  return repository.getActiveDeliveries();
});

/// Provider pour l'historique des livraisons
final deliveryHistoryProvider = FutureProvider<List<SwaDelivery>>((ref) async {
  final repository = ref.watch(deliveryRepositoryProvider);
  return repository.getDeliveryHistory();
});
