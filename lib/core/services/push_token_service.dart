// Notifications push (FCM) de l'application SWA.
//
// - Envoie le jeton FCM au backend Sikapi (il sert à prévenir l'utilisateur).
// - Affiche les notifications reçues pendant que l'application est ouverte
//   (Android ne les montre pas toutes seules dans ce cas).
// Le jeton est envoyé au démarrage et à chaque connexion, et renvoyé à chaque
// renouvellement par Firebase.

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../config/swa_environment.dart';
import 'auth_token_coordinator.dart';

class PushTokenService {
  static bool _tokenListening = false;
  static bool _foregroundListening = false;
  static bool _localReady = false;
  static final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  static Future<void> syncToken() async {
    if (kIsWeb) return;
    try {
      await _createChannel();
      // Android 13+ : sans cette autorisation, les notifications sont bloquées.
      await FirebaseMessaging.instance.requestPermission();
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _send(token);
      }
      if (!_tokenListening) {
        _tokenListening = true;
        FirebaseMessaging.instance.onTokenRefresh.listen(_send);
      }
      if (!_foregroundListening) {
        _foregroundListening = true;
        FirebaseMessaging.onMessage.listen(_showForeground);
      }
    } catch (e) {
      debugPrint('PushTokenService: $e');
    }
  }

  static Future<void> _createChannel() async {
    await _ensureLocal();
    final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      'sika_default',
      'Notifications Sika',
      importance: Importance.high,
    ));
  }

  static Future<void> _ensureLocal() async {
    if (_localReady) return;
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _localReady = true;
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    try {
      await _ensureLocal();
      await _local.show(
        message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
        notification.title ?? 'SWA',
        notification.body ?? '',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'sika_default',
            'Notifications Sika',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (e) {
      debugPrint('PushTokenService (affichage): $e');
    }
  }

  static Future<void> _send(String token) async {
    final access = await AuthTokenCoordinator.readAccessToken();
    if (access == null) return;
    final dio = Dio(BaseOptions(
      baseUrl: SwaAppConfig.apiBaseUrl,
      headers: {'Authorization': 'Bearer $access'},
      validateStatus: (status) => status != null && status < 500,
    ));
    await dio.post<dynamic>(
      '/push/tokens',
      data: {
        'token': token,
        'platform': defaultTargetPlatform.name,
        'device_info': 'swa',
      },
    );
  }
}
