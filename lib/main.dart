// Point d'entrée de l'application SWA Flutter
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/swa_theme.dart';
import 'core/app/swa_router.dart';
import 'core/config/swa_environment.dart';

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    final token = await FirebaseMessaging.instance.getToken();
    // ignore: avoid_print
    print('🔑 FCM Token SWA: $token');
  } catch (e) {
    // ignore: avoid_print
    print('⚠️ Firebase SWA: $e');
  }
  await SwaAppConfig.initialize();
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