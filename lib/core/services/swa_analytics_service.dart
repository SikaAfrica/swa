// Service d'analytics pour SWA Flutter
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/swa_models.dart';
import 'swa_api_service.dart';

class SwaAnalyticsService {
  static final SwaAnalyticsService _instance = SwaAnalyticsService._internal();
  factory SwaAnalyticsService() => _instance;
  SwaAnalyticsService._internal();

  final SwaApiService _apiService = SwaApiService();
  SharedPreferences? _prefs;
  bool _isInitialized = false;

  // Cache local pour les analytics
  SwaAnalytics? _cachedAnalytics;
  DateTime? _lastAnalyticsUpdate;
  static const Duration _cacheValidity = Duration(minutes: 30);

  // === INITIALISATION ===

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      print('SwaAnalyticsService initialized');
    } catch (e) {
      print('Failed to initialize SwaAnalyticsService: $e');
      rethrow;
    }
  }

  // === ANALYTICS GÉNÉRALES ===

  /// Récupérer les analytics générales
  Future<SwaAnalytics> getAnalytics({bool forceRefresh = false}) async {
    await _ensureInitialized();

    // Vérifier le cache
    if (!forceRefresh && 
        _cachedAnalytics != null && 
        _lastAnalyticsUpdate != null &&
        DateTime.now().difference(_lastAnalyticsUpdate!) < _cacheValidity) {
      return _cachedAnalytics!;
    }

    try {
      final response = await _apiService.getAnalytics();
      if (response.success && response.data != null) {
        _cachedAnalytics = response.data!;
        _lastAnalyticsUpdate = DateTime.now();
        await _saveAnalyticsToCache(_cachedAnalytics!);
        return _cachedAnalytics!;
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      // En cas d'erreur, retourner les données du cache si disponibles
      if (_cachedAnalytics != null) {
        return _cachedAnalytics!;
      }
      
      // Sinon, retourner des données par défaut
      return _getDefaultAnalytics();
    }
  }

  /// Récupérer les analytics d'une propriété
  Future<PropertyAnalytics> getPropertyAnalytics(String propertyId) async {
    await _ensureInitialized();

    try {
      final response = await _apiService.getPropertyAnalytics(propertyId);
      if (response.success && response.data != null) {
        return response.data!;
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      // Retourner des données par défaut en cas d'erreur
      return PropertyAnalytics(
        views: 0,
        inquiries: 0,
        favorites: 0,
        shares: 0,
        rating: 0.0,
        reviewCount: 0,
        lastViewed: DateTime.now(),
      );
    }
  }

  // === TRACKING ===

  /// Tracker une vue de propriété
  Future<void> trackPropertyView(String propertyId) async {
    await _ensureInitialized();

    try {
      await _apiService.trackPropertyView(propertyId);
      
      // Mettre à jour le cache local
      await _incrementLocalCounter('property_views_$propertyId');
      await _updateLastViewed(propertyId);
    } catch (e) {
      print('Failed to track property view: $e');
    }
  }

  /// Tracker une demande de contact
  Future<void> trackPropertyInquiry(String propertyId) async {
    await _ensureInitialized();

    try {
      await _apiService.trackPropertyInquiry(propertyId);
      
      // Mettre à jour le cache local
      await _incrementLocalCounter('property_inquiries_$propertyId');
    } catch (e) {
      print('Failed to track property inquiry: $e');
    }
  }

  /// Tracker un ajout aux favoris
  Future<void> trackFavoriteAdded(String propertyId) async {
    await _ensureInitialized();
    await _incrementLocalCounter('property_favorites_$propertyId');
  }

  /// Tracker un partage
  Future<void> trackPropertyShared(String propertyId) async {
    await _ensureInitialized();
    await _incrementLocalCounter('property_shares_$propertyId');
  }

  /// Tracker une recherche
  Future<void> trackSearch(String query, {int resultCount = 0}) async {
    await _ensureInitialized();
    
    // Sauvegarder la recherche
    final searches = await _getRecentSearches();
    searches.insert(0, {
      'query': query,
      'resultCount': resultCount,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // Garder seulement les 10 dernières recherches
    if (searches.length > 10) {
      searches.removeRange(10, searches.length);
    }
    
    await _prefs!.setString('recent_searches', jsonEncode(searches));
  }

  // === MÉTRIQUES LOCALES ===

  /// Récupérer les métriques locales
  Future<Map<String, int>> getLocalMetrics() async {
    await _ensureInitialized();
    
    final keys = _prefs!.getKeys();
    final metrics = <String, int>{};
    
    for (final key in keys) {
      if (key.startsWith('property_') && key.contains('_')) {
        final value = _prefs!.getInt(key) ?? 0;
        metrics[key] = value;
      }
    }
    
    return metrics;
  }

  /// Récupérer les recherches récentes
  Future<List<Map<String, dynamic>>> getRecentSearches() async {
    await _ensureInitialized();
    return await _getRecentSearches();
  }

  /// Récupérer les propriétés les plus vues
  Future<List<Map<String, dynamic>>> getMostViewedProperties() async {
    await _ensureInitialized();
    
    final metrics = await getLocalMetrics();
    final propertyViews = <String, int>{};
    
    for (final entry in metrics.entries) {
      if (entry.key.startsWith('property_views_')) {
        final propertyId = entry.key.replaceFirst('property_views_', '');
        propertyViews[propertyId] = entry.value;
      }
    }
    
    final sortedProperties = propertyViews.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedProperties.take(10).map((entry) => {
      'propertyId': entry.key,
      'views': entry.value,
    }).toList();
  }

  // === RAPPORTS ===

  /// Générer un rapport d'activité
  Future<Map<String, dynamic>> generateActivityReport({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await _ensureInitialized();
    
    final now = DateTime.now();
    final start = startDate ?? now.subtract(const Duration(days: 30));
    final end = endDate ?? now;
    
    final metrics = await getLocalMetrics();
    final searches = await getRecentSearches();
    
    // Filtrer les recherches par période
    final filteredSearches = searches.where((search) {
      final timestamp = DateTime.parse(search['timestamp']);
      return timestamp.isAfter(start) && timestamp.isBefore(end);
    }).toList();
    
    return {
      'period': {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      },
      'totalSearches': filteredSearches.length,
      'uniqueSearches': filteredSearches.map((s) => s['query']).toSet().length,
      'totalPropertyViews': metrics.entries
          .where((e) => e.key.startsWith('property_views_'))
          .fold(0, (sum, e) => sum + e.value),
      'totalInquiries': metrics.entries
          .where((e) => e.key.startsWith('property_inquiries_'))
          .fold(0, (sum, e) => sum + e.value),
      'totalFavorites': metrics.entries
          .where((e) => e.key.startsWith('property_favorites_'))
          .fold(0, (sum, e) => sum + e.value),
      'totalShares': metrics.entries
          .where((e) => e.key.startsWith('property_shares_'))
          .fold(0, (sum, e) => sum + e.value),
      'mostSearchedTerms': _getMostSearchedTerms(filteredSearches),
      'mostViewedProperties': await getMostViewedProperties(),
    };
  }

  // === MÉTHODES PRIVÉES ===

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  Future<void> _incrementLocalCounter(String key) async {
    final currentValue = _prefs!.getInt(key) ?? 0;
    await _prefs!.setInt(key, currentValue + 1);
  }

  Future<void> _updateLastViewed(String propertyId) async {
    await _prefs!.setString('last_viewed_$propertyId', DateTime.now().toIso8601String());
  }

  Future<List<Map<String, dynamic>>> _getRecentSearches() async {
    final searchesJson = _prefs!.getString('recent_searches');
    if (searchesJson == null) return [];
    
    try {
      final List<dynamic> searches = jsonDecode(searchesJson);
      return searches.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveAnalyticsToCache(SwaAnalytics analytics) async {
    try {
      await _prefs!.setString('cached_analytics', jsonEncode(analytics.toJson()));
      await _prefs!.setString('analytics_cache_time', DateTime.now().toIso8601String());
    } catch (e) {
      print('Failed to save analytics to cache: $e');
    }
  }

  Future<SwaAnalytics?> _loadAnalyticsFromCache() async {
    try {
      final analyticsJson = _prefs!.getString('cached_analytics');
      final cacheTimeStr = _prefs!.getString('analytics_cache_time');
      
      if (analyticsJson != null && cacheTimeStr != null) {
        final cacheTime = DateTime.parse(cacheTimeStr);
        if (DateTime.now().difference(cacheTime) < _cacheValidity) {
          return SwaAnalytics.fromJson(jsonDecode(analyticsJson));
        }
      }
    } catch (e) {
      print('Failed to load analytics from cache: $e');
    }
    return null;
  }

  SwaAnalytics _getDefaultAnalytics() {
    return SwaAnalytics(
      totalProperties: 0,
      totalViews: 0,
      totalInquiries: 0,
      conversionRate: 0.0,
      topProperties: [],
      monthlyStats: [],
    );
  }

  List<Map<String, dynamic>> _getMostSearchedTerms(List<Map<String, dynamic>> searches) {
    final termCounts = <String, int>{};
    
    for (final search in searches) {
      final query = search['query'] as String;
      termCounts[query] = (termCounts[query] ?? 0) + 1;
    }
    
    final sortedTerms = termCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedTerms.take(5).map((entry) => {
      'term': entry.key,
      'count': entry.value,
    }).toList();
  }

  // === NETTOYAGE ===

  /// Nettoyer les données de cache
  Future<void> clearCache() async {
    await _ensureInitialized();
    
    final keys = _prefs!.getKeys();
    for (final key in keys) {
      if (key.startsWith('property_') || 
          key.startsWith('cached_') || 
          key.startsWith('recent_') ||
          key.startsWith('last_viewed_')) {
        await _prefs!.remove(key);
      }
    }
    
    _cachedAnalytics = null;
    _lastAnalyticsUpdate = null;
  }

  /// Réinitialiser le service
  Future<void> reset() async {
    await clearCache();
    _isInitialized = false;
  }
}
