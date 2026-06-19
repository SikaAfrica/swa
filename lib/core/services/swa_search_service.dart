// Service de recherche pour SWA Flutter
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/swa_models.dart';
import 'swa_api_service.dart';

class SwaSearchService {
  static final SwaSearchService _instance = SwaSearchService._internal();
  factory SwaSearchService() => _instance;
  SwaSearchService._internal();

  final SwaApiService _apiService = SwaApiService();
  SharedPreferences? _prefs;
  bool _isInitialized = false;

  // Cache pour les résultats de recherche
  final Map<String, List<Property>> _searchCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheValidity = Duration(minutes: 15);

  // === INITIALISATION ===

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      print('SwaSearchService initialized');
    } catch (e) {
      print('Failed to initialize SwaSearchService: $e');
      rethrow;
    }
  }

  // === RECHERCHE ===

  /// Rechercher des propriétés
  Future<List<Property>> searchProperties({
    required String query,
    PropertySearchParams? params,
    bool useCache = true,
  }) async {
    await _ensureInitialized();

    final searchKey = _generateSearchKey(query, params);
    
    // Vérifier le cache
    if (useCache && _isCacheValid(searchKey)) {
      return _searchCache[searchKey]!;
    }

    try {
      final response = await _apiService.searchProperties(
        query: query,
        params: params,
      );

      if (response.success && response.data != null) {
        final results = response.data!;
        
        // Mettre en cache
        _searchCache[searchKey] = results;
        _cacheTimestamps[searchKey] = DateTime.now();
        
        // Sauvegarder la recherche
        await _saveSearchToHistory(query, results.length);
        
        return results;
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      print('Search failed: $e');
      
      // Retourner les résultats du cache si disponibles
      if (_searchCache.containsKey(searchKey)) {
        return _searchCache[searchKey]!;
      }
      
      return [];
    }
  }

  /// Recherche rapide (suggestions)
  Future<List<String>> getSearchSuggestions(String query) async {
    await _ensureInitialized();

    if (query.length < 2) return [];

    try {
      // Récupérer les suggestions depuis l'API
      final response = await _apiService.dio.get('/search/suggestions', queryParameters: {
        'q': query,
        'limit': 10,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return List<String>.from(data['data']);
        }
      }
    } catch (e) {
      print('Failed to get search suggestions: $e');
    }

    // Fallback: suggestions basées sur l'historique
    return await _getSuggestionsFromHistory(query);
  }

  /// Recherche par filtres avancés
  Future<List<Property>> searchByFilters(PropertySearchParams params) async {
    await _ensureInitialized();

    final searchKey = _generateSearchKey('filters', params);
    
    // Vérifier le cache
    if (_isCacheValid(searchKey)) {
      return _searchCache[searchKey]!;
    }

    try {
      final response = await _apiService.getProperties(params: params);

      if (response.success && response.data != null) {
        final results = response.data!;
        
        // Mettre en cache
        _searchCache[searchKey] = results;
        _cacheTimestamps[searchKey] = DateTime.now();
        
        return results;
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      print('Filter search failed: $e');
      
      // Retourner les résultats du cache si disponibles
      if (_searchCache.containsKey(searchKey)) {
        return _searchCache[searchKey]!;
      }
      
      return [];
    }
  }

  // === SUGGESTIONS ET AUTOCOMPLÉTION ===

  /// Récupérer les suggestions de villes
  Future<List<String>> getCitySuggestions(String query) async {
    await _ensureInitialized();

    if (query.length < 2) return [];

    try {
      final response = await _apiService.dio.get('/search/cities', queryParameters: {
        'q': query,
        'limit': 10,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return List<String>.from(data['data']);
        }
      }
    } catch (e) {
      print('Failed to get city suggestions: $e');
    }

    // Fallback: villes populaires
    return _getPopularCities().where((city) => 
      city.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  /// Récupérer les suggestions de quartiers
  Future<List<String>> getNeighborhoodSuggestions(String city, String query) async {
    await _ensureInitialized();

    if (query.length < 2) return [];

    try {
      final response = await _apiService.dio.get('/search/neighborhoods', queryParameters: {
        'city': city,
        'q': query,
        'limit': 10,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return List<String>.from(data['data']);
        }
      }
    } catch (e) {
      print('Failed to get neighborhood suggestions: $e');
    }

    return [];
  }

  // === HISTORIQUE DE RECHERCHE ===

  /// Récupérer l'historique de recherche
  Future<List<SearchHistoryItem>> getSearchHistory({int limit = 20}) async {
    await _ensureInitialized();

    try {
      final historyJson = _prefs!.getString('search_history');
      if (historyJson == null) return [];

      final List<dynamic> history = jsonDecode(historyJson);
      return history.map((item) => SearchHistoryItem.fromJson(item)).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp))
        ..take(limit);
    } catch (e) {
      print('Failed to load search history: $e');
      return [];
    }
  }

  /// Effacer l'historique de recherche
  Future<void> clearSearchHistory() async {
    await _ensureInitialized();
    await _prefs!.remove('search_history');
  }

  /// Supprimer un élément de l'historique
  Future<void> removeFromHistory(String query) async {
    await _ensureInitialized();

    final history = await getSearchHistory();
    history.removeWhere((item) => item.query == query);
    
    await _saveSearchHistory(history);
  }

  // === RECHERCHES POPULAIRES ===

  /// Récupérer les recherches populaires
  Future<List<String>> getPopularSearches({int limit = 10}) async {
    await _ensureInitialized();

    try {
      final response = await _apiService.dio.get('/search/popular', queryParameters: {
        'limit': limit,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          return List<String>.from(data['data']);
        }
      }
    } catch (e) {
      print('Failed to get popular searches: $e');
    }

    // Fallback: recherches populaires locales
    return await _getLocalPopularSearches(limit);
  }

  // === MÉTHODES PRIVÉES ===

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  String _generateSearchKey(String query, PropertySearchParams? params) {
    final paramsStr = params?.toJson().toString() ?? '';
    return '${query}_$paramsStr';
  }

  bool _isCacheValid(String key) {
    if (!_searchCache.containsKey(key) || !_cacheTimestamps.containsKey(key)) {
      return false;
    }

    final cacheTime = _cacheTimestamps[key]!;
    return DateTime.now().difference(cacheTime) < _cacheValidity;
  }

  Future<void> _saveSearchToHistory(String query, int resultCount) async {
    final history = await getSearchHistory();
    
    // Supprimer les doublons
    history.removeWhere((item) => item.query == query);
    
    // Ajouter la nouvelle recherche
    history.insert(0, SearchHistoryItem(
      query: query,
      resultCount: resultCount,
      timestamp: DateTime.now(),
    ));
    
    // Garder seulement les 50 dernières recherches
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    
    await _saveSearchHistory(history);
  }

  Future<void> _saveSearchHistory(List<SearchHistoryItem> history) async {
    final historyJson = jsonEncode(history.map((item) => item.toJson()).toList());
    await _prefs!.setString('search_history', historyJson);
  }

  Future<List<String>> _getSuggestionsFromHistory(String query) async {
    final history = await getSearchHistory();
    return history
        .where((item) => item.query.toLowerCase().contains(query.toLowerCase()))
        .map((item) => item.query)
        .take(5)
        .toList();
  }

  Future<List<String>> _getLocalPopularSearches(int limit) async {
    final history = await getSearchHistory();
    final queryCounts = <String, int>{};
    
    for (final item in history) {
      queryCounts[item.query] = (queryCounts[item.query] ?? 0) + 1;
    }
    
    final sortedQueries = queryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedQueries.take(limit).map((entry) => entry.key).toList();
  }

  List<String> _getPopularCities() {
    return [
      'Abidjan',
      'Yamoussoukro',
      'Bouaké',
      'Daloa',
      'San-Pédro',
      'Korhogo',
      'Man',
      'Gagnoa',
      'Divo',
      'Anyama',
      'Cocody',
      'Marcory',
      'Plateau',
      'Riviera',
      'Angré',
    ];
  }

  // === NETTOYAGE ===

  /// Nettoyer le cache de recherche
  Future<void> clearCache() async {
    _searchCache.clear();
    _cacheTimestamps.clear();
  }

  /// Réinitialiser le service
  Future<void> reset() async {
    await clearCache();
    await clearSearchHistory();
    _isInitialized = false;
  }
}

// === CLASSE POUR L'HISTORIQUE ===

class SearchHistoryItem {
  final String query;
  final int resultCount;
  final DateTime timestamp;

  const SearchHistoryItem({
    required this.query,
    required this.resultCount,
    required this.timestamp,
  });

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) {
    return SearchHistoryItem(
      query: json['query'],
      resultCount: json['resultCount'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'resultCount': resultCount,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
