// Point d'entrée de l'application SWA Flutter
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/push_token_service.dart';
import 'core/theme/swa_theme.dart';
import 'core/app/swa_router.dart';
import 'core/config/swa_environment.dart';
import 'core/providers/swa_providers.dart';
import 'core/providers/theme_provider.dart';
import 'core/offline/swa_offline_service.dart';
import 'core/services/sika_integration_service.dart';

const _androidFirebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBm1ihMSaZ1evXy4UVww3TwKFIXMSECt_U',
  appId: '1:781841592156:android:4a8543d5e02bec31629b99',
  messagingSenderId: '781841592156',
  projectId: 'sika-5a426',
  storageBucket: 'sika-5a426.firebasestorage.app',
);

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SwaAppConfig.initialize();

  try {
    if (kIsWeb) {
      // Sur web, Firebase nécessite une FirebaseOptions spécifique (appId web).
      // Les push notifications FCM ne sont pas supportées ici sans config web.
      print('⚠️ Firebase SWA: configuration web non disponible');
    } else {
      await Firebase.initializeApp(options: _androidFirebaseOptions);
      PushTokenService.syncToken();
      FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    }
  } catch (e) {
    // ignore: avoid_print
    print('⚠️ Firebase SWA: $e');
  }

  // Initialiser le service offline SQLite avec sync avancé
  try {
    await SwaOfflineService().init();
    print('✅ SwaOfflineService initialisé (SQLite)');
  } catch (e) {
    print('⚠️ Erreur initialisation SwaOfflineService: $e');
  }

  // Initialiser le service d'intégration SIKA
  try {
    final sikaService = SikaIntegrationService();
    await sikaService.initialize();
    print('✅ SikaIntegrationService initialisé (Storage + API Client)');
  } catch (e) {
    print('⚠️ Erreur initialisation SikaIntegrationService: $e');
  }

  runApp(
    const ProviderScope(
      child: SwaApp(),
    ),
  );
}

class SwaApp extends ConsumerStatefulWidget {
  const SwaApp({super.key});

  @override
  ConsumerState<SwaApp> createState() => _SwaAppState();
}

class _SwaAppState extends ConsumerState<SwaApp> {
  @override
  void initState() {
    super.initState();
    // S'assurer que le theme provider est initialisé
    Future.microtask(() => ref.read(themeProvider));
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return Consumer(
      builder: (context, ref, _) {
        final themeData = ref.watch(themeDataProvider);
        return MaterialApp.router(
          title: 'SWA - Immobilier Intelligent',
          theme: themeData,
          routerConfig: router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}