import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/swa_environment.dart';
import '../models/swa_models.dart';
import '../services/satellite_auth_interceptor.dart';
import '../services/swa_preferences_service.dart';
import '../services/swa_fcm_service.dart';

export '../services/swa_preferences_service.dart';
export 'auth_provider.dart';

// ─── Dio configuré (token auto) ──────────────────────────────────────────────

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: SwaAppConfig.apiBaseUrl,
      connectTimeout: SwaAppConfig.connectTimeout,
      receiveTimeout: SwaAppConfig.receiveTimeout,
      headers: SwaAppConfig.defaultHeaders,
    ),
  );
  dio.interceptors.add(SatelliteAuthInterceptor());
  return dio;
});

// ─── Helpers parse ────────────────────────────────────────────────────────────

List<T> _parseList<T>(
  dynamic data,
  String key,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (data == null) return [];
  final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
  final raw = map[key] ?? (data is List ? data : null);
  if (raw is! List) return [];
  return raw
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

// ─── Helper query params pour PropertySearchParams ───────────────────────────

Map<String, dynamic> _buildQueryParams(PropertySearchParams p) {
  final q = <String, dynamic>{'page': p.page, 'limit': p.limit};
  if (p.query != null && p.query!.isNotEmpty) q['search'] = p.query;
  if (p.type != null) q['type'] = p.type!.name;
  if (p.transaction != null) q['transaction'] = p.transaction!.name;
  if (p.city != null && p.city!.isNotEmpty) q['city'] = p.city;
  if (p.minPrice != null) q['min_price'] = p.minPrice;
  if (p.maxPrice != null) q['max_price'] = p.maxPrice;
  if (p.minBedrooms != null) q['bedrooms'] = p.minBedrooms;
  if (p.isPromoted != null) q['is_promoted'] = p.isPromoted;
  if (p.agentId != null && p.agentId!.isNotEmpty) q['agent_id'] = p.agentId;
  // Recherche par rayon géo : les 3 paramètres sont envoyés ensemble
  // (l'API renvoie 400 si seul un sous-ensemble est fourni).
  if (p.hasGeoSearch) {
    q['lat'] = p.lat;
    q['lng'] = p.lng;
    q['radius_km'] = p.radiusKm;
  }
  return q;
}

// ─── Provider global de recherche propriétés (accessible depuis nav bar) ─────

final swaSearchParamsProvider = StateProvider<PropertySearchParams>(
  (ref) => const PropertySearchParams(),
);

// ─── Provider global de recherche visites ─────────────────────────────────────

final swaVisitSearchQueryProvider = StateProvider<String>((ref) => '');

// ─── Propriétés ──────────────────────────────────────────────────────────────

final swaPropertiesProvider =
    FutureProvider.family<List<Property>, PropertySearchParams>((ref, params) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/swa/properties',
      queryParameters: _buildQueryParams(params),
    );
    print('[SWA] /swa/properties status=${response.statusCode} data=${response.data.runtimeType}');
    print('[SWA] data keys=${response.data is Map ? (response.data as Map).keys.toList() : "not a map"}');
    final list = _parseList<Property>(
      response.data,
      'properties',
      (json) => Property.fromJson(json),
    );
    print('[SWA] parsed ${list.length} properties');
    return list;
  } on DioException catch (e) {
    print('[SWA] DioException: ${e.type} ${e.response?.statusCode} ${e.message}');
    print('[SWA] response body: ${e.response?.data}');
    rethrow;
  } catch (e, st) {
    print('[SWA] Error: $e');
    print('[SWA] Stack: $st');
    rethrow;
  }
});

// ─── Propriétés paginées (scroll infini) ────────────────────────────────────

/// État accumulé pour le scroll infini de la liste des propriétés.
class SwaPropertiesPageState {
  final List<Property> items;
  final PageMeta? meta;
  final bool isLoading; // chargement de la 1re page
  final bool isLoadingMore; // chargement d'une page suivante
  final Object? error;

  const SwaPropertiesPageState({
    this.items = const [],
    this.meta,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  bool get hasMore => meta?.hasMore ?? false;
  int get total => meta?.total ?? items.length;

  SwaPropertiesPageState copyWith({
    List<Property>? items,
    PageMeta? meta,
    bool? isLoading,
    bool? isLoadingMore,
    Object? error,
    bool clearError = false,
  }) {
    return SwaPropertiesPageState(
      items: items ?? this.items,
      meta: meta ?? this.meta,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Notifier gérant la pagination/scroll infini d'une recherche de propriétés.
/// La clé de famille correspond aux filtres ; la page courante est gérée en
/// interne et incrémentée à chaque `loadMore()`.
class SwaPropertiesNotifier extends StateNotifier<SwaPropertiesPageState> {
  SwaPropertiesNotifier(this._dio, this._params)
      : super(const SwaPropertiesPageState()) {
    loadFirst();
  }

  final Dio _dio;
  final PropertySearchParams _params;
  int _page = 1;

  Future<void> loadFirst() async {
    _page = 1;
    state = const SwaPropertiesPageState(isLoading: true);
    try {
      final (items, meta) = await _fetchPage(1);
      state = SwaPropertiesPageState(items: items, meta: meta);
    } catch (e) {
      state = SwaPropertiesPageState(error: e);
    }
  }

  Future<void> refresh() => loadFirst();

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    final nextPage = _page + 1;
    try {
      final (items, meta) = await _fetchPage(nextPage);
      _page = nextPage;
      state = state.copyWith(
        items: [...state.items, ...items],
        meta: meta,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e);
    }
  }

  Future<(List<Property>, PageMeta)> _fetchPage(int page) async {
    final params = _params.copyWith(page: page);
    final response = await _dio.get(
      '/swa/properties',
      queryParameters: _buildQueryParams(params),
    );
    final data = response.data;
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final items = _parseList<Property>(
      data,
      'properties',
      (json) => Property.fromJson(json),
    );
    final meta = PageMeta.fromResponse(
      map,
      fallbackPage: page,
      fallbackLimit: params.limit,
      itemCount: items.length,
    );
    return (items, meta);
  }
}

final swaPropertiesPaginatedProvider = StateNotifierProvider.family<
    SwaPropertiesNotifier, SwaPropertiesPageState, PropertySearchParams>(
  (ref, params) => SwaPropertiesNotifier(ref.watch(dioProvider), params),
);

final swaPropertyProvider =
    FutureProvider.family<Property?, String>((ref, propertyId) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/properties/$propertyId');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final prop = data['property'];
      if (prop is Map<String, dynamic>) return Property.fromJson(prop);
      if (data['id'] != null) return Property.fromJson(data);
    }
    return null;
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) return null;
    rethrow;
  }
});

// ─── Favoris ─────────────────────────────────────────────────────────────────

final swaFavoritesProvider = FutureProvider<List<Property>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/favorites');
    return _parseList<Property>(
      response.data,
      'properties',
      (json) => Property.fromJson(json),
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
      return [];
    }
    rethrow;
  }
});

final swaIsFavoriteProvider =
    FutureProvider.family<bool, String>((ref, propertyId) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/favorites/$propertyId');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data['is_favorite'] as bool? ?? false;
    }
    return false;
  } on DioException catch (_) {
    return false;
  }
});

// Notifier favoris (add / remove)
class SwaFavoritesNotifier extends StateNotifier<AsyncValue<List<Property>>> {
  final Dio _dio;
  final Ref _ref;

  SwaFavoritesNotifier(this._dio, this._ref)
      : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _dio.get('/swa/favorites');
      final list = _parseList<Property>(
        response.data,
        'properties',
        (json) => Property.fromJson(json),
      );
      state = AsyncValue.data(list);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
        state = const AsyncValue.data([]);
      } else {
        state = AsyncValue.error(e, e.stackTrace ?? StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() => _load();

  Future<void> addFavorite(String propertyId) async {
    try {
      await _dio.post('/swa/favorites/$propertyId');
      _ref.invalidate(swaFavoritesProvider);
      _ref.invalidate(swaIsFavoriteProvider(propertyId));
      await _load();
    } catch (_) {}
  }

  Future<void> removeFavorite(String propertyId) async {
    try {
      await _dio.delete('/swa/favorites/$propertyId');
      state = state.whenData(
        (list) => list.where((p) => p.id != propertyId).toList(),
      );
      _ref.invalidate(swaFavoritesProvider);
      _ref.invalidate(swaIsFavoriteProvider(propertyId));
    } catch (_) {}
  }
}

final swaFavoritesNotifierProvider =
    StateNotifierProvider<SwaFavoritesNotifier, AsyncValue<List<Property>>>(
  (ref) => SwaFavoritesNotifier(ref.watch(dioProvider), ref),
);

// ─── Agents / Espaces ────────────────────────────────────────────────────────

final swaAgentsListProvider = FutureProvider<List<Agent>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/agents', queryParameters: {'limit': 50});
    return _parseList<Agent>(
      response.data,
      'agents',
      (json) => Agent.fromJson(json),
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
      return [];
    }
    rethrow;
  }
});

final swaAgentsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, int>((ref, limit) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/swa/agents',
      queryParameters: {'limit': limit},
    );
    return _parseList<Map<String, dynamic>>(
      response.data,
      'agents',
      (json) => json,
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
      return [];
    }
    rethrow;
  }
});

final swaAgentByIdProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, agentId) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/agents/$agentId');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final agent = data['agent'];
      if (agent is Map<String, dynamic>) return agent;
      if (data['id'] != null) return data;
    }
    return null;
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) return null;
    rethrow;
  }
});

final swaMyAgentProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/agents/me');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final agent = data['agent'];
      if (agent is Map<String, dynamic>) return agent;
      if (data['id'] != null) return data;
    }
    return null;
  } catch (_) {
    return null;
  }
});

// ─── Statut en ligne agent ────────────────────────────────────────────────────

/// Récupère le statut en ligne d'un agent spécifique (is_online + last_seen).
/// Utilisé pour afficher le badge en ligne sur la SpacePage et PropertyDetailPage.
final agentOnlineStatusProvider =
    FutureProvider.family<({bool isOnline, DateTime? lastSeen}), String>(
  (ref, agentId) async {
    final dio = ref.watch(dioProvider);
    try {
      final response = await dio.get('/swa/agents/$agentId');
      final data = response.data;
      final agentMap = data is Map<String, dynamic>
          ? (data['agent'] as Map<String, dynamic>? ?? (data['id'] != null ? data : null))
          : null;
      if (agentMap == null) return (isOnline: false, lastSeen: null);
      final isOnline = agentMap['is_online'] as bool? ?? false;
      final lastSeenRaw = agentMap['last_seen'];
      final lastSeen = lastSeenRaw != null ? DateTime.tryParse(lastSeenRaw.toString()) : null;
      return (isOnline: isOnline, lastSeen: lastSeen);
    } catch (_) {
      return (isOnline: false, lastSeen: null);
    }
  },
);

/// Met à jour le statut en ligne de l'agent connecté.
Future<void> setMyAgentOnlineStatus(Ref ref, bool isOnline) async {
  final dio = ref.read(dioProvider);
  try {
    await dio.patch('/swa/agents/me/online', data: {'is_online': isOnline});
    ref.invalidate(swaMyAgentProvider);
  } catch (_) {}
}

// ─── Visites ─────────────────────────────────────────────────────────────────

final swaVisitsProvider = FutureProvider<List<Visit>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/swa/visits',
      queryParameters: {'limit': 100},
    );
    return _parseList<Visit>(
      response.data,
      'visits',
      (json) => Visit.fromJson(json),
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
      return [];
    }
    rethrow;
  }
});

// Notifier visites (cancel / update)
class SwaVisitsNotifier extends StateNotifier<AsyncValue<List<Visit>>> {
  final Dio _dio;
  final Ref _ref;

  SwaVisitsNotifier(this._dio, this._ref)
      : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _dio.get(
        '/swa/visits',
        queryParameters: {'limit': 100},
      );
      final list = _parseList<Visit>(
        response.data,
        'visits',
        (json) => Visit.fromJson(json),
      );
      state = AsyncValue.data(list);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
        state = const AsyncValue.data([]);
      } else {
        state = AsyncValue.error(e, e.stackTrace ?? StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() => _load();

  Future<bool> cancelVisit(String visitId) async {
    try {
      await _dio.put('/swa/visits/$visitId', data: {'status': 'cancelled'});
      state = state.whenData(
        (list) => list.map((v) {
          if (v.id == visitId) return v.copyWith(status: 'cancelled');
          return v;
        }).toList(),
      );
      _ref.invalidate(swaVisitsProvider);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final swaVisitsNotifierProvider =
    StateNotifierProvider<SwaVisitsNotifier, AsyncValue<List<Visit>>>(
  (ref) => SwaVisitsNotifier(ref.watch(dioProvider), ref),
);

// ─── Notifications ────────────────────────────────────────────────────────────

class SwaNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  const SwaNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory SwaNotification.fromJson(Map<String, dynamic> json) {
    return SwaNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? 'general',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  SwaNotification copyWith({bool? isRead}) => SwaNotification(
        id: id,
        title: title,
        message: message,
        type: type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );
}

class SwaNotificationsNotifier
    extends StateNotifier<AsyncValue<List<SwaNotification>>> {
  final Dio _dio;

  SwaNotificationsNotifier(this._dio) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final response = await _dio.get(
        '/swa/notifications',
        queryParameters: {'limit': 50},
      );
      final data = response.data;
      List<SwaNotification> list = [];
      if (data is Map<String, dynamic>) {
        final raw = data['notifications'];
        if (raw is List) {
          list = raw
              .whereType<Map>()
              .map((e) => SwaNotification.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      state = AsyncValue.data(list);
    } catch (_) {
      state = const AsyncValue.data([]);
    }
  }

  Future<void> refresh() => _load();

  Future<void> markAsRead(String notificationId) async {
    try {
      await _dio.put('/swa/notifications/$notificationId/read');
      state = state.whenData(
        (list) => list
            .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
            .toList(),
      );
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _dio.put('/swa/notifications/read-all');
      state = state.whenData(
        (list) => list.map((n) => n.copyWith(isRead: true)).toList(),
      );
    } catch (_) {}
  }

  Future<void> delete(String notificationId) async {
    try {
      await _dio.delete('/swa/notifications/$notificationId');
      state = state.whenData(
        (list) => list.where((n) => n.id != notificationId).toList(),
      );
    } catch (_) {}
  }

  int get unreadCount => state.whenOrNull(
        data: (list) => list.where((n) => !n.isRead).length,
      ) ?? 0;
}

final swaNotificationsProvider =
    StateNotifierProvider<SwaNotificationsNotifier, AsyncValue<List<SwaNotification>>>(
  (ref) => SwaNotificationsNotifier(ref.watch(dioProvider)),
);

// ─── Préférences utilisateur ──────────────────────────────────────────────────

class SwaPreferencesNotifier extends StateNotifier<SwaPreferences> {
  SwaPreferencesNotifier() : super(const SwaPreferences()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SwaPreferencesService.load();
    state = prefs;
  }

  Future<void> update(SwaPreferences Function(SwaPreferences) updater) async {
    final updated = updater(state);
    state = updated;
    await SwaPreferencesService.save(updated);
  }

  Future<void> reset() async {
    await SwaPreferencesService.reset();
    state = const SwaPreferences();
  }
}

final swaPreferencesProvider =
    StateNotifierProvider<SwaPreferencesNotifier, SwaPreferences>(
  (ref) => SwaPreferencesNotifier(),
);

// ─── Abonnement Pro agent ─────────────────────────────────────────────────────

/// Vérifie si un agent a un abonnement SWA actif (trial ou active).
/// Retourne {hasPro, tier, status}
final agentSubscriptionStatusProvider = FutureProvider.family<
    ({bool hasPro, String? tier, String status}), String>((ref, agentId) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/agents/$agentId/subscription-status');
    final data = response.data as Map<String, dynamic>? ?? {};
    return (
      hasPro: data['has_pro'] as bool? ?? false,
      tier: data['tier']?.toString(),
      status: data['status']?.toString() ?? 'unknown',
    );
  } catch (_) {
    return (hasPro: false, tier: null, status: 'unknown');
  }
});

// ─── Visites en attente (reçues, pas encore acceptées) ───────────────────────

final swaPendingVisitsProvider = FutureProvider<List<Visit>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/visits/pending');
    return _parseList<Visit>(response.data, 'visits', (j) => Visit.fromJson(j));
  } on DioException catch (e) {
    if (e.response?.statusCode == 401 || e.response?.statusCode == 404) return [];
    rethrow;
  }
});

/// Envoyer une demande de visite live
Future<Visit?> requestVisit(
  WidgetRef ref, {
  required String propertyId,
  required String agentId,
  String? conversationId,
  String? notes,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/swa/visits/request', data: {
    'property_id': propertyId,
    'agent_id': agentId,
    if (conversationId != null) 'conversation_id': conversationId,
    if (notes != null) 'notes': notes,
  });
  final data = response.data as Map<String, dynamic>?;
  if (data == null) return null;
  ref.invalidate(swaVisitsProvider);
  ref.invalidate(swaPendingVisitsProvider);
  return Visit.fromJson(data);
}

/// Accepter une demande de visite reçue
Future<Visit?> acceptVisit(WidgetRef ref, String visitId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.put('/swa/visits/$visitId/accept');
  final data = response.data as Map<String, dynamic>?;
  if (data == null) return null;
  ref.invalidate(swaVisitsProvider);
  ref.invalidate(swaPendingVisitsProvider);
  return Visit.fromJson(data);
}

// ─── Abonnements SWA ──────────────────────────────────────────────────────────

class SwaSubscriptionPlan {
  final String id;
  final String name;
  final int price;
  final String currency;
  final List<String> features;
  final int? liveMinutesPerMonth;
  final bool liveUnlimited;
  final int extraCallPrice;

  const SwaSubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.features,
    this.liveMinutesPerMonth,
    required this.liveUnlimited,
    required this.extraCallPrice,
  });

  factory SwaSubscriptionPlan.fromJson(Map<String, dynamic> j) {
    return SwaSubscriptionPlan(
      id: j['id'] as String,
      name: j['name'] as String,
      price: (j['price'] as num).toInt(),
      currency: j['currency'] as String? ?? 'XOF',
      features: List<String>.from(j['features'] ?? []),
      liveMinutesPerMonth: j['live_minutes_per_month'] as int?,
      liveUnlimited: j['live_unlimited'] as bool? ?? false,
      extraCallPrice: (j['extra_call_price'] as num?)?.toInt() ?? 0,
    );
  }
}

class SwaActiveSubscription {
  final String subscriptionId;
  final String planId;
  final String planName;
  final int amountPaid;
  final String status;
  final bool liveUnlimited;
  final int? liveMinutesRemaining;
  final DateTime expiresAt;

  const SwaActiveSubscription({
    required this.subscriptionId,
    required this.planId,
    required this.planName,
    required this.amountPaid,
    required this.status,
    required this.liveUnlimited,
    this.liveMinutesRemaining,
    required this.expiresAt,
  });

  factory SwaActiveSubscription.fromJson(Map<String, dynamic> j) {
    return SwaActiveSubscription(
      subscriptionId: j['subscription_id'] as String? ?? '',
      planId: j['plan_id'] as String? ?? '',
      planName: j['plan_name'] as String? ?? '',
      amountPaid: (j['amount_paid'] as num?)?.toInt() ?? 0,
      status: j['status'] as String? ?? 'active',
      liveUnlimited: j['live_unlimited'] as bool? ?? false,
      liveMinutesRemaining: j['live_minutes_remaining'] as int?,
      expiresAt: j['expires_at'] != null
          ? DateTime.tryParse(j['expires_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// Plans disponibles
final swaSubscriptionPlansProvider = FutureProvider<List<SwaSubscriptionPlan>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/subscriptions/plans');
    final data = response.data as Map<String, dynamic>;
    final plans = data['plans'] as List? ?? [];
    return plans.map((p) => SwaSubscriptionPlan.fromJson(Map<String, dynamic>.from(p as Map))).toList();
  } catch (_) {
    return [];
  }
});

// Abonnement actif de l'utilisateur
final swaMySubscriptionProvider = FutureProvider<SwaActiveSubscription?>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/subscriptions/me');
    final data = response.data as Map<String, dynamic>;
    final sub = data['subscription'];
    if (sub == null) return null;
    return SwaActiveSubscription.fromJson(Map<String, dynamic>.from(sub as Map));
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) return null;
    return null;
  } catch (_) {
    return null;
  }
});

// Souscrire à un plan
Future<Map<String, dynamic>> swaSubscribe(WidgetRef ref, String planId, String paymentMethod) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/swa/subscriptions/subscribe', data: {
    'plan_id': planId,
    'payment_method': paymentMethod,
  });
  ref.invalidate(swaMySubscriptionProvider);
  return response.data as Map<String, dynamic>;
}

// Annuler l'abonnement
Future<void> swaCancelSubscription(WidgetRef ref) async {
  final dio = ref.read(dioProvider);
  await dio.post('/swa/subscriptions/cancel');
  ref.invalidate(swaMySubscriptionProvider);
}

// ─── Guards d'abonnement ──────────────────────────────────────────────────────

/// True si l'utilisateur a un abonnement actif (Standard, Pro ou Infinite)
final swaHasActiveSubscriptionProvider = Provider<bool>((ref) {
  return ref.watch(swaMySubscriptionProvider).whenOrNull(
        data: (sub) => sub != null && sub.status == 'active',
      ) ?? false;
});

/// True si l'utilisateur a un abonnement Pro ou Infinite
final swaHasProSubscriptionProvider = Provider<bool>((ref) {
  return ref.watch(swaMySubscriptionProvider).whenOrNull(
        data: (sub) {
          if (sub == null || sub.status != 'active') return false;
          return sub.planId == 'pro' || sub.planId == 'infinite';
        },
      ) ?? false;
});

// ─── Notifications Push FCM ─────────────────────────────────────────────────

/// Provider pour le service FCM
final swaFCMServiceProvider = Provider<SwaFCMService>((ref) {
  final dio = ref.watch(dioProvider);
  return SwaFCMService(dio: dio);
});

/// Provider pour l'état d'initialisation FCM
final swaFCMInitializedProvider = FutureProvider<bool>((ref) async {
  final fcmService = ref.read(swaFCMServiceProvider);
  await fcmService.initialize();
  return fcmService.isInitialized;
});
