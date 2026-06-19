// 📁 core/providers/swa_idjowle_provider.dart
// Providers pour le service SWA + IDJOWLÊ

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/sika_sync_service.dart';
import '../services/swa_idjowle_service.dart';
import '../../../sika/lib/core/services/idjowle_call_service.dart';

/// Provider pour le service SWA + IDJOWLÊ
final swaIdjowleServiceProvider = Provider<SwaIdjowleService>((ref) {
  final idjowleService = ref.watch(idjowleCallServiceProvider);
  final syncService = ref.watch(sikaSyncServiceProvider);
  final dio = Dio();
  
  // Configuration base pour les appels API SWA
  dio.options.baseUrl = 'http://localhost:8000'; // À adapter selon environnement
  
  return SwaIdjowleService(
    idjowleService: idjowleService,
    syncService: syncService,
    dio: dio,
  );
});

/// Provider pour les visites actives
final activeVisitsProvider = FutureProvider<List<SwaVisitSession>>((ref) async {
  final swaIdjowleService = ref.watch(swaIdjowleServiceProvider);
  
  // TODO: Récupérer l'ID utilisateur depuis le provider d'auth
  final userId = 'current_user_id'; // Placeholder
  
  return await swaIdjowleService.getActiveVisits(userId);
});

/// Provider pour le statut de visite d'une propriété
final propertyVisitStatusProvider = FutureProvider.family<bool, String>((ref, propertyId) async {
  final swaIdjowleService = ref.watch(swaIdjowleServiceProvider);
  
  return await swaIdjowleService.hasActiveVisit(propertyId);
});

/// Provider pour une session de visite spécifique
final visitSessionProvider = FutureProvider.family<SwaVisitSession?, String>((ref, visitCode) async {
  final swaIdjowleService = ref.watch(swaIdjowleServiceProvider);
  
  // TODO: Récupérer l'ID utilisateur depuis le provider d'auth
  final userId = 'current_user_id'; // Placeholder
  
  try {
    return await swaIdjowleService.joinPropertyVisit(
      visitCode: visitCode,
      userId: userId,
    );
  } catch (e) {
    return null; // Code invalide ou erreur
  }
});

/// Provider pour le statut de visite en temps réel
class VisitStatusNotifier extends StateNotifier<SwaVisitStatus> {
  VisitStatusNotifier() : super(SwaVisitStatus.initiating);
  
  void updateStatus(SwaVisitStatus newStatus) {
    state = newStatus;
  }
  
  void reset() {
    state = SwaVisitStatus.initiating;
  }
}

final visitStatusProvider = StateNotifierProvider<VisitStatusNotifier, SwaVisitStatus>((ref) {
  return VisitStatusNotifier();
});
