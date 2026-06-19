// Configuration SWA Flutter pour l'intégration SIKA
class SwaConfig {
  // === CONFIGURATION SIKA ===
  static const String sikaBaseUrl = 'https://api.sika.ci';
  static const String sikaApiVersion = 'v1';
  static const String sikaSpaceId = 'swa';
  static const String sikaSpaceName = 'SWA - Immobilier Intelligent';
  
  // === CONFIGURATION API ===
  static const String apiBaseUrl = '$sikaBaseUrl/$sikaApiVersion/$sikaSpaceId';
  static const String apiTimeout = '30s';
  static const int maxRetries = 3;
  
  // === CONFIGURATION IDJOWLE ===
  static const String idjowleBaseUrl = '$sikaBaseUrl/idjowle';
  static const String idjowleSpaceId = 'swa';
  static const String idjowleSpaceName = 'SWA Immobilier';
  
  // === CONFIGURATION ANALYTICS ===
  static const String analyticsEndpoint = '$apiBaseUrl/analytics';
  static const String trackingEndpoint = '$apiBaseUrl/tracking';
  
  // === CONFIGURATION CACHE ===
  static const Duration cacheValidity = Duration(minutes: 30);
  static const int maxCacheSize = 100;
  
  // === CONFIGURATION UI ===
  static const String appName = 'SWA';
  static const String appDescription = 'Immobilier Intelligent';
  static const String appVersion = '1.0.0';
  
  // === CONFIGURATION COULEURS ===
  static const String primaryColor = '#6B7280'; // Gris principal
  static const String secondaryColor = '#374151'; // Gris secondaire
  static const String accentColor = '#1F2937'; // Gris accent
  
  // === CONFIGURATION FONCTIONNALITÉS ===
  static const bool enableAnalytics = true;
  static const bool enableTracking = true;
  static const bool enableCaching = true;
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;
  
  // === CONFIGURATION DÉVELOPPEMENT ===
  static const bool isDebugMode = true;
  static const bool enableLogging = true;
  static const String logLevel = 'debug';
  
  // === MÉTHODES UTILITAIRES ===
  
  /// Récupérer l'URL complète de l'API
  static String getApiUrl(String endpoint) {
    return '$apiBaseUrl$endpoint';
  }
  
  /// Récupérer l'URL complète d'IDJOWLE
  static String getIdjowleUrl(String endpoint) {
    return '$idjowleBaseUrl$endpoint';
  }
  
  /// Récupérer la configuration de l'espace SIKA
  static Map<String, dynamic> getSikaSpaceConfig() {
    return {
      'id': sikaSpaceId,
      'name': sikaSpaceName,
      'type': 'immobilier',
      'description': 'Espace immobilier intelligent pour la gestion des propriétés',
      'color': primaryColor,
      'icon': 'home',
      'features': [
        'properties',
        'search',
        'favorites',
        'analytics',
        'visits',
        'agents',
        'spaces',
      ],
    };
  }
  
  /// Récupérer la configuration de l'application
  static Map<String, dynamic> getAppConfig() {
    return {
      'name': appName,
      'description': appDescription,
      'version': appVersion,
      'spaceId': sikaSpaceId,
      'spaceName': sikaSpaceName,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'accentColor': accentColor,
      'features': {
        'analytics': enableAnalytics,
        'tracking': enableTracking,
        'caching': enableCaching,
        'offlineMode': enableOfflineMode,
        'pushNotifications': enablePushNotifications,
      },
      'api': {
        'baseUrl': apiBaseUrl,
        'timeout': apiTimeout,
        'maxRetries': maxRetries,
      },
      'cache': {
        'validity': cacheValidity.inMinutes,
        'maxSize': maxCacheSize,
      },
    };
  }
  
  /// Vérifier si une fonctionnalité est activée
  static bool isFeatureEnabled(String feature) {
    switch (feature) {
      case 'analytics':
        return enableAnalytics;
      case 'tracking':
        return enableTracking;
      case 'caching':
        return enableCaching;
      case 'offlineMode':
        return enableOfflineMode;
      case 'pushNotifications':
        return enablePushNotifications;
      default:
        return false;
    }
  }
  
  /// Récupérer la configuration de debug
  static Map<String, dynamic> getDebugConfig() {
    return {
      'isDebugMode': isDebugMode,
      'enableLogging': enableLogging,
      'logLevel': logLevel,
      'apiBaseUrl': apiBaseUrl,
      'idjowleBaseUrl': idjowleBaseUrl,
      'sikaSpaceId': sikaSpaceId,
    };
  }
}
