// Service Firebase Cloud Messaging — Push Notifications SWA
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SwaFCMService {
  final Dio dio;
  final Logger _logger = Logger();
  String? _fcmToken;
  bool _isInitialized = false;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  SwaFCMService({required this.dio});

  Future<void> initialize() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Permissions
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      _logger.i('[FCM] Permission: ${settings.authorizationStatus}');

      await _initLocalNotifications();

      // Token initial
      _fcmToken = await messaging.getToken();
      _logger.i('[FCM] Token: $_fcmToken');
      if (_fcmToken != null) {
        await _sendTokenToServer(_fcmToken!);
      }

      // Refresh token
      messaging.onTokenRefresh.listen((newToken) async {
        _logger.i('[FCM] Token refreshed: $newToken');
        _fcmToken = newToken;
        await _sendTokenToServer(newToken);
      });

      // Messages en foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _logger.i('[FCM] Foreground message: ${message.notification?.title}');
        _showLocalNotification(message);
      });

      _isInitialized = true;
    } catch (e) {
      _logger.e('[FCM] Erreur initialisation: $e');
      _isInitialized = false;
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        _logger.i('Notification tap payload: ${response.payload}');
      },
    );
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'swa_default_channel',
      'SWA Notifications',
      channelDescription: 'Notifications de l\'application SWA',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      details,
      payload: message.data.toString(),
    );
  }

  Future<void> _sendTokenToServer(String token) async {
    try {
      String platform;
      if (Platform.isAndroid) {
        platform = 'android';
      } else if (Platform.isIOS) {
        platform = 'ios';
      } else {
        platform = 'web';
      }

      await dio.post('/swa/fcm/token', data: {
        'token': token,
        'platform': platform,
      });
      _logger.i('Token FCM envoyé au serveur');
    } catch (e) {
      _logger.e('Erreur envoi token FCM: $e');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      _logger.i('[FCM] Subscribed to topic: $topic');
    } catch (e) {
      _logger.e('[FCM] Erreur subscribe topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      _logger.i('[FCM] Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.e('[FCM] Erreur unsubscribe topic: $e');
    }
  }

  Future<void> deleteToken() async {
    if (_fcmToken != null) {
      try {
        await dio.delete('/swa/fcm/token/$_fcmToken');
      } catch (e) {
        _logger.e('Erreur suppression token serveur: $e');
      }
    }

    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      _logger.e('[FCM] Erreur deleteToken: $e');
    }

    _fcmToken = null;
    _logger.i('[FCM] Token supprimé');
  }

  String? get fcmToken => _fcmToken;
  bool get isReady => _fcmToken != null;
  bool get isInitialized => _isInitialized;
}
