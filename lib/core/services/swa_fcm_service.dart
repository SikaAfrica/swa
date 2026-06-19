// Service Firebase Cloud Messaging — Push Notifications SWA
// MODE PLACEHOLDER : Compile sans Firebase (à activer quand Firebase est configuré)

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

// TODO: Décommenter quand Firebase est configuré
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SwaFCMService {
  final Dio dio;
  final Logger _logger = Logger();
  String? _fcmToken;
  bool _isInitialized = false;
  
  // Plugin pour notifications locales - TODO: activer avec flutter_local_notifications
  // final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  SwaFCMService({required this.dio});

  /// Initialiser FCM (mode placeholder)
  Future<void> initialize() async {
    _logger.i('[FCM] Mode placeholder - Firebase non configuré');
    _logger.i('[FCM] Pour activer:');
    _logger.i('  1. Ajouter firebase_core, firebase_messaging, flutter_local_notifications dans pubspec.yaml');
    _logger.i('  2. Configurer google-services.json (Android) et GoogleService-Info.plist (iOS)');
    _logger.i('  3. Remplacer ce fichier par la version complète');
    
    // Mode placeholder : rien à faire
    _isInitialized = false;
  }

  // TODO: Décommenter quand Firebase est configuré
  // /// Initialiser les notifications locales
  // Future<void> _initLocalNotifications() async {
  //   const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  //   const iosSettings = DarwinInitializationSettings();
  //   
  //   const initSettings = InitializationSettings(
  //     android: androidSettings,
  //     iOS: iosSettings,
  //   );
  //   
  //   await _localNotifications.initialize(
  //     initSettings,
  //     onDidReceiveNotificationResponse: (response) {
  //       _logger.i('Notification locale tap: ${response.payload}');
  //     },
  //   );
  // }

  /// Envoyer le token FCM au backend (placeholder)
  Future<void> _sendTokenToServer(String token) async {
    try {
      await dio.post('/swa/fcm/token', data: {
        'token': token,
        'platform': 'flutter',
      });
      _logger.i('Token FCM envoyé au serveur');
    } catch (e) {
      _logger.e('Erreur envoi token FCM: $e');
    }
  }

  /// S'abonner à un topic (placeholder)
  Future<void> subscribeToTopic(String topic) async {
    _logger.i('[FCM] subscribeToTopic: $topic (placeholder)');
    // TODO: await FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  /// Se désabonner d'un topic (placeholder)
  Future<void> unsubscribeFromTopic(String topic) async {
    _logger.i('[FCM] unsubscribeFromTopic: $topic (placeholder)');
    // TODO: await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
  }

  /// Supprimer token (logout)
  Future<void> deleteToken() async {
    if (_fcmToken != null) {
      try {
        await dio.delete('/swa/fcm/token/$_fcmToken');
      } catch (e) {
        _logger.e('Erreur suppression token serveur: $e');
      }
    }
    
    // TODO: await FirebaseMessaging.instance.deleteToken();
    _fcmToken = null;
    _logger.i('[FCM] Token supprimé (placeholder)');
  }

  String? get fcmToken => _fcmToken;
  bool get isReady => _fcmToken != null;
  bool get isInitialized => _isInitialized;
}
