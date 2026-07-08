// Point d'entrée de l'application SWA Flutter
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/swa_theme.dart';
import 'core/app/swa_router.dart';
import 'core/config/swa_environment.dart';
import 'core/providers/swa_providers.dart';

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

  final container = ProviderContainer();

  try {
    if (kIsWeb) {
      // Sur web, Firebase nécessite une FirebaseOptions spécifique (appId web).
      // Les push notifications FCM ne sont pas supportées ici sans config web.
      print('⚠️ Firebase SWA: configuration web non disponible');
    } else {
      await Firebase.initializeApp(options: _androidFirebaseOptions);
      FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

      final fcmService = container.read(swaFCMServiceProvider);
      await fcmService.initialize();
    }
  } catch (e) {
    // ignore: avoid_print
    print('⚠️ Firebase SWA: $e');
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SwaApp(),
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
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'SWA - Immobilier Intelligent',
      theme: SwaTheme.lightTheme,
      darkTheme: SwaTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}