// 📁 core/providers/idjowle_djassi_providers.dart
// Providers pour les services IDJOWLÊ et DJASSI dans l'app satellite SWA

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../services/sika_sync_service.dart';
import '../services/idjowle_sync_service.dart';
import '../services/djassi_sync_service.dart';

/// Provider pour le service IDJOWLÊ
final idjowleSyncServiceProvider = Provider<IdjowleSyncService>((ref) {
  final syncService = ref.watch(sikaSyncServiceProvider);
  final dio = Dio();
  
  return IdjowleSyncService(
    syncService: syncService,
    dio: dio,
  );
});

/// Provider pour le service DJASSI
final djassiSyncServiceProvider = Provider<DjassiSyncService>((ref) {
  final syncService = ref.watch(sikaSyncServiceProvider);
  final dio = Dio();
  
  return DjassiSyncService(
    syncService: syncService,
    dio: dio,
  );
});

