// 📁 core/config/swa_environment.dart
// Configuration centralisée des environnements pour l'application SWA

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';

enum SwaEnvironment {
  development,
  staging,
  production,
}

class SwaAppConfig {
  // Environnement actuel (peut être changé selon le build)
  static final SwaEnvironment _currentEnvironment = () {
    const env = String.fromEnvironment('SWA_ENV', defaultValue: 'development');
    switch (env) {
      case 'production':
        return SwaEnvironment.production;
      case 'staging':
        return SwaEnvironment.staging;
      default:
        return SwaEnvironment.development;
    }
  }();
  
  // Version de l'API à utiliser
  static const String apiVersion = 'v1';
  
  // Version de l'application (à mettre à jour lors des releases)
  static const String appVersion = '1.0.0';
  
  // Nom de l'application
  static const String appName = 'SWA';

  static const String _defineApiBaseUrl = String.fromEnvironment('SWA_API_BASE_URL', defaultValue: '');
  static const String _prefsApiBaseUrlKey = 'swa_api_base_url_override';
  static String? _apiBaseUrlOverrideFromPrefs;
  
  /// Retourne l'environnement actuel
  static SwaEnvironment get current => _currentEnvironment;
  
  /// Vérifie si on est en développement
  static bool get isDevelopment => _currentEnvironment == SwaEnvironment.development;
  
  /// Vérifie si on est en staging
  static bool get isStaging => _currentEnvironment == SwaEnvironment.staging;
  
  /// Vérifie si on est en production
  static bool get isProduction => _currentEnvironment == SwaEnvironment.production;
  
  /// Retourne l'URL de base de l'API selon l'environnement
  /// En développement : backend sikapi local (http://192.168.1.3:8000)
  /// Pour émulateur Android : utiliser http://192.168.1.3:8000
  static String get apiBaseUrl {
    switch (_currentEnvironment) {
      case SwaEnvironment.development:
        final defineOverride = _defineApiBaseUrl.trim();
        if (defineOverride.isNotEmpty) return defineOverride;

        final override = _apiBaseUrlOverrideFromPrefs?.trim();
        if (override != null && override.isNotEmpty) return override;

        const devBaseUrl = String.fromEnvironment('SWA_DEV_API_BASE_URL', defaultValue: '');
        if (devBaseUrl.isNotEmpty) return devBaseUrl;
        if (kIsWeb) return 'http://localhost:8000';
        final isAndroid = defaultTargetPlatform == TargetPlatform.android;
        return isAndroid ? 'http://192.168.1.8:8000' : 'http://localhost:8000';
      case SwaEnvironment.staging:
        return 'https://staging-api.sika.app';
      case SwaEnvironment.production:
        return 'https://api.sika.app';
    }
  }

  static Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiBaseUrlOverrideFromPrefs = prefs.getString(_prefsApiBaseUrlKey);
    } on Exception {
      _apiBaseUrlOverrideFromPrefs = null;
    }
  }

  static String? get apiBaseUrlOverride => _apiBaseUrlOverrideFromPrefs;

  static Future<void> setApiBaseUrlOverride(String? url) async {
    final trimmed = url?.trim();
    final value = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    _apiBaseUrlOverrideFromPrefs = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value == null) {
        await prefs.remove(_prefsApiBaseUrlKey);
      } else {
        await prefs.setString(_prefsApiBaseUrlKey, value);
      }
    } on Exception {
      return;
    }
  }

  static Future<void> clearApiBaseUrlOverride() async {
    await setApiBaseUrlOverride(null);
  }
  
  /// Retourne le chemin de base de l'API SWA
  static String get swaApiBasePath => '/swa';
  
  /// Retourne l'URL complète de l'API SWA
  static String get swaApiBaseUrl => '$apiBaseUrl$swaApiBasePath';
  
  /// Retourne le chemin de base pour l'intégration/synchronisation
  static String get integrationApiBasePath => '/api/integration';
  
  /// Retourne l'URL complète pour l'intégration
  static String get integrationApiBaseUrl => '$apiBaseUrl$integrationApiBasePath';
  
  /// Construit l'URL absolue d'un media (image, fichier upload).
  /// Si [path] est déjà une URL absolue (http/https), la retourne telle quelle.
  /// Sinon, la préfixe avec [apiBaseUrl].
  static String mediaUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final p = path.startsWith('/') ? path : '/$path';
    return '$base$p';
  }

  // Configuration de debug
  static bool get enableLogging => isDevelopment || isStaging;
  static bool get enableCrashReporting => isProduction;
  static bool get enableAnalytics => isProduction;
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Headers par défaut
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-App-Name': appName,
    'X-App-Version': appVersion,
    'X-API-Version': apiVersion,
  };
}

