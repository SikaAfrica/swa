// Service API pour SWA Flutter
import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/swa_environment.dart';
import '../models/swa_models.dart';
import 'idjowle_sync_service.dart';
import 'djassi_sync_service.dart';

class SwaApiService {
  static final SwaApiService _instance = SwaApiService._internal();
  factory SwaApiService() => _instance;
  SwaApiService._internal();

  late Dio _dio;
  String? _baseUrl;
  String? _authToken;

  // Initialisation
  void initialize({String? baseUrl, String? authToken}) {
    _baseUrl = baseUrl ?? SwaAppConfig.swaApiBaseUrl;
    _authToken = authToken;
    
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl!,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      },
    ));

    // Intercepteur pour la gestion des erreurs
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        print('API Error: ${error.message}');
        handler.next(error);
      },
    ));
  }

  ApiResponse<T> _parseObjectResponse<T>(
    dynamic raw, {
    required String objectKey,
    required T Function(Map<String, dynamic>) fromJson,
  }) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final ok = map['status'] == 'success';
    final obj = map[objectKey];
    if (!ok) {
      return ApiResponse<T>(success: false, message: map['detail']?.toString() ?? 'Erreur', data: null);
    }
    if (obj is Map<String, dynamic>) {
      return ApiResponse<T>(success: true, message: 'OK', data: fromJson(obj));
    }
    return ApiResponse<T>(success: true, message: 'OK', data: null);
  }

  ApiResponse<List<T>> _parseListResponse<T>(
    dynamic raw, {
    required String listKey,
    required T Function(Map<String, dynamic>) fromJson,
  }) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final ok = map['status'] == 'success';
    if (!ok) {
      return ApiResponse<List<T>>(success: false, message: map['detail']?.toString() ?? 'Erreur', data: const []);
    }
    final list = map[listKey];
    if (list is List) {
      final items = list.whereType<Map<String, dynamic>>().map(fromJson).toList();
      return ApiResponse<List<T>>(success: true, message: 'OK', data: items);
    }
    return ApiResponse<List<T>>(success: true, message: 'OK', data: const []);
  }

  ApiResponse<bool> _parseSuccessOnly(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final ok = map['status'] == 'success';
    return ApiResponse<bool>(success: ok, message: ok ? 'OK' : (map['detail']?.toString() ?? 'Erreur'), data: ok);
  }

  ApiResponse<bool> _parseBoolResponse(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final ok = map['status'] == 'success';
    return ApiResponse<bool>(success: ok, message: ok ? 'OK' : (map['detail']?.toString() ?? 'Erreur'), data: ok);
  }

  // === PROPRIÉTÉS ===

  /// Récupérer la liste des propriétés
  Future<ApiResponse<List<Property>>> getProperties({
    PropertySearchParams? params,
  }) async {
    try {
      final response = await _dio.get('/properties', queryParameters: _buildQueryParams(params));
      return _parseListResponse<Property>(
        response.data,
        listKey: 'properties',
        fromJson: (json) => Property.fromJson(json),
      );
    } catch (e) {
      return _handleError<List<Property>>(e);
    }
  }

  /// Récupérer une propriété par ID
  Future<ApiResponse<Property>> getProperty(String propertyId) async {
    try {
      final response = await _dio.get('/properties/$propertyId');
      return _parseObjectResponse<Property>(
        response.data,
        objectKey: 'property',
        fromJson: (json) => Property.fromJson(json),
      );
    } catch (e) {
      return _handleError<Property>(e);
    }
  }

  /// Rechercher des propriétés
  Future<ApiResponse<List<Property>>> searchProperties({
    required String query,
    PropertySearchParams? params,
  }) async {
    try {
      final searchParams = (params ?? PropertySearchParams()).copyWith(query: query);
      final response = await _dio.get('/properties', queryParameters: _buildQueryParams(searchParams));
      return _parseListResponse<Property>(
        response.data,
        listKey: 'properties',
        fromJson: (json) => Property.fromJson(json),
      );
    } catch (e) {
      return _handleError<List<Property>>(e);
    }
  }

  /// Créer une nouvelle propriété
  Future<ApiResponse<Property>> createProperty(
    Property property, {
    required String agentId,
    IdjowleSyncService? idjowleSync,
    DjassiSyncService? djassiSync,
  }) async {
    try {
      final payload = {
        'title': property.title,
        'description': property.description,
        'price': property.price,
        'property_type': property.type.name,
        'transaction': property.transaction.name,
        'address': {
          'street': property.location.address,
          'city': property.location.city,
          'country': property.location.country,
        },
        'area': property.area,
        'bedrooms': property.bedrooms,
        'bathrooms': property.bathrooms,
        'agent_id': agentId,
        'images': property.images,
        'features': property.features,
      };
      final response = await _dio.post('/properties/', data: payload);
      final apiResponse = _parseObjectResponse<Property>(
        response.data,
        objectKey: 'property',
        fromJson: (json) => Property.fromJson(json),
      );

      // Intégration IDJOWLÊ et DJASSI après création réussie
      if (apiResponse.success && apiResponse.data != null) {
        await _integrateWithIdjowleDjassi(
          apiResponse.data!,
          idjowleSync: idjowleSync,
          djassiSync: djassiSync,
        );
      }

      return apiResponse;
    } catch (e) {
      return _handleError<Property>(e);
    }
  }

  /// Intégration avec IDJOWLÊ et DJASSI
  Future<void> _integrateWithIdjowleDjassi(
    Property property, {
    IdjowleSyncService? idjowleSync,
    DjassiSyncService? djassiSync,
  }) async {
    try {
      // Créer une conversation IDJOWLÊ si agent disponible
      if (idjowleSync != null && property.agentId != null && property.agentId!.isNotEmpty) {
        await idjowleSync.createPropertyConversation(
          propertyId: property.id,
          participants: [property.agentId!],
          propertyData: {
            'title': property.title,
            'location': '${property.location.address}, ${property.location.city}',
            'price': property.price,
            'currency': property.currency,
            'type': property.type.name,
          },
        );
      }

      // Partager vers DJASSI
      if (djassiSync != null) {
        await djassiSync.shareProperty(
          propertyId: property.id,
          propertyData: {
            'title': property.title,
            'location': '${property.location.address}, ${property.location.city}',
            'price': property.price,
            'currency': property.currency,
            'type': property.type.name,
          },
        );
      }
    } catch (e) {
      print('⚠️ Erreur intégration IDJOWLÊ/DJASSI SWA (non bloquant): $e');
    }
  }

  /// Mettre à jour une propriété
  Future<ApiResponse<Property>> updateProperty(String propertyId, Property property) async {
    try {
      final response = await _dio.put('/properties/$propertyId', data: property.toJson());
      return _parseObjectResponse<Property>(
        response.data,
        objectKey: 'property',
        fromJson: (json) => Property.fromJson(json),
      );
    } catch (e) {
      return _handleError<Property>(e);
    }
  }

  /// Supprimer une propriété
  Future<ApiResponse<bool>> deleteProperty(String propertyId) async {
    try {
      final response = await _dio.delete('/properties/$propertyId');
      return _parseBoolResponse(response.data);
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  // === FAVORIS ===

  /// Récupérer les favoris
  Future<ApiResponse<List<Property>>> getFavorites() async {
    try {
      final response = await _dio.get('/favorites');
      return _parseListResponse<Property>(
        response.data,
        listKey: 'properties',
        fromJson: (json) => Property.fromJson(json),
      );
    } catch (e) {
      return _handleError<List<Property>>(e);
    }
  }

  /// Ajouter aux favoris
  Future<ApiResponse<bool>> addToFavorites(String propertyId) async {
    try {
      final response = await _dio.post('/favorites', data: {'property_id': propertyId});
      return _parseSuccessOnly(response.data);
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  /// Supprimer des favoris
  Future<ApiResponse<bool>> removeFromFavorites(String propertyId) async {
    try {
      final response = await _dio.delete('/favorites/$propertyId');
      return _parseSuccessOnly(response.data);
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  // === ESPACES IMMOBILIERS ===

  /// Récupérer la liste des espaces
  Future<ApiResponse<List<RealEstateSpace>>> getSpaces() async {
    try {
      // Dans sikapi, les "espaces" côté client correspondent aux agents
      final response = await _dio.get('/agents');
      return _parseListResponse<RealEstateSpace>(
        response.data,
        listKey: 'agents',
        fromJson: (json) => RealEstateSpace(
          id: (json['id'] ?? '').toString(),
          name: (json['name'] ?? '').toString(),
          description: (json['about'] ?? '').toString(),
          type: (json['role'] ?? '').toString(),
          profileImage: json['avatar'] as String?,
          coverImage: json['cover_image'] as String?,
          contactInfo: ContactInfo(
            phone: (json['phone'] ?? '').toString(),
            whatsapp: null,
            email: (json['email'] ?? '').toString(),
            address: null,
            city: null,
            country: null,
          ),
          socialMedia: const SocialMedia(website: null, facebook: null, instagram: null, linkedin: null),
          status: (json['is_verified'] == true) ? 'verified' : 'unverified',
          createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
          updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
          stats: SpaceStats(
            totalProperties: (json['total_properties'] ?? 0) as int,
            soldProperties: 0,
            rentedProperties: 0,
            totalViews: 0,
            totalContacts: 0,
          ),
        ),
      );
    } catch (e) {
      return _handleError<List<RealEstateSpace>>(e);
    }
  }

  /// Récupérer un espace par ID
  Future<ApiResponse<RealEstateSpace>> getSpace(String spaceId) async {
    try {
      final response = await _dio.get('/agents/$spaceId');
      return _parseObjectResponse<RealEstateSpace>(
        response.data,
        objectKey: 'agent',
        fromJson: (json) => RealEstateSpace(
          id: (json['id'] ?? '').toString(),
          name: (json['name'] ?? '').toString(),
          description: (json['about'] ?? '').toString(),
          type: (json['role'] ?? '').toString(),
          profileImage: json['avatar'] as String?,
          coverImage: json['cover_image'] as String?,
          contactInfo: ContactInfo(
            phone: (json['phone'] ?? '').toString(),
            whatsapp: null,
            email: (json['email'] ?? '').toString(),
            address: null,
            city: null,
            country: null,
          ),
          socialMedia: const SocialMedia(website: null, facebook: null, instagram: null, linkedin: null),
          status: (json['is_verified'] == true) ? 'verified' : 'unverified',
          createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
          updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
          stats: SpaceStats(
            totalProperties: (json['total_properties'] ?? 0) as int,
            soldProperties: 0,
            rentedProperties: 0,
            totalViews: 0,
            totalContacts: 0,
          ),
        ),
      );
    } catch (e) {
      return _handleError<RealEstateSpace>(e);
    }
  }

  /// Créer un nouvel espace (via agent)
  Future<ApiResponse<RealEstateSpace>> createSpace(RealEstateSpace space) async {
    try {
      // Dans sikapi, les "espaces" correspondent aux agents
      final response = await _dio.post('/agents', data: {
        'name': space.name,
        'description': space.description,
        'type': space.type,
        'profile_image': space.profileImage,
        'cover_image': space.coverImage,
        'contact_info': {
          'phone': space.contactInfo.phone,
          'email': space.contactInfo.email,
          'address': space.contactInfo.address,
          'city': space.contactInfo.city,
          'country': space.contactInfo.country,
        },
        'social_media': {
          'website': space.socialMedia.website,
          'facebook': space.socialMedia.facebook,
          'instagram': space.socialMedia.instagram,
          'linkedin': space.socialMedia.linkedin,
        },
      });
      return _parseObjectResponse<RealEstateSpace>(
        response.data,
        objectKey: 'agent',
        fromJson: (json) => RealEstateSpace(
          id: (json['id'] ?? '').toString(),
          name: (json['name'] ?? '').toString(),
          description: (json['about'] ?? '').toString(),
          type: (json['role'] ?? '').toString(),
          profileImage: json['avatar'] as String?,
          coverImage: json['cover_image'] as String?,
          contactInfo: ContactInfo(
            phone: (json['phone'] ?? '').toString(),
            whatsapp: null,
            email: (json['email'] ?? '').toString(),
            address: null,
            city: null,
            country: null,
          ),
          socialMedia: const SocialMedia(website: null, facebook: null, instagram: null, linkedin: null),
          status: (json['is_verified'] == true) ? 'verified' : 'unverified',
          createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
          updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
          stats: SpaceStats(
            totalProperties: (json['total_properties'] ?? 0) as int,
            soldProperties: 0,
            rentedProperties: 0,
            totalViews: 0,
            totalContacts: 0,
          ),
        ),
      );
    } catch (e) {
      return _handleError<RealEstateSpace>(e);
    }
  }

  /// Mettre à jour un espace (via agent)
  Future<ApiResponse<RealEstateSpace>> updateSpace(String spaceId, RealEstateSpace space) async {
    try {
      final response = await _dio.put('/agents/$spaceId', data: {
        'name': space.name,
        'description': space.description,
        'type': space.type,
        'profile_image': space.profileImage,
        'cover_image': space.coverImage,
        'contact_info': {
          'phone': space.contactInfo.phone,
          'email': space.contactInfo.email,
          'address': space.contactInfo.address,
          'city': space.contactInfo.city,
          'country': space.contactInfo.country,
        },
        'social_media': {
          'website': space.socialMedia.website,
          'facebook': space.socialMedia.facebook,
          'instagram': space.socialMedia.instagram,
          'linkedin': space.socialMedia.linkedin,
        },
      });
      return _parseObjectResponse<RealEstateSpace>(
        response.data,
        objectKey: 'agent',
        fromJson: (json) => RealEstateSpace(
          id: (json['id'] ?? '').toString(),
          name: (json['name'] ?? '').toString(),
          description: (json['about'] ?? '').toString(),
          type: (json['role'] ?? '').toString(),
          profileImage: json['avatar'] as String?,
          coverImage: json['cover_image'] as String?,
          contactInfo: ContactInfo(
            phone: (json['phone'] ?? '').toString(),
            whatsapp: null,
            email: (json['email'] ?? '').toString(),
            address: null,
            city: null,
            country: null,
          ),
          socialMedia: const SocialMedia(website: null, facebook: null, instagram: null, linkedin: null),
          status: (json['is_verified'] == true) ? 'verified' : 'unverified',
          createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
          updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
          stats: SpaceStats(
            totalProperties: (json['total_properties'] ?? 0) as int,
            soldProperties: 0,
            rentedProperties: 0,
            totalViews: 0,
            totalContacts: 0,
          ),
        ),
      );
    } catch (e) {
      return _handleError<RealEstateSpace>(e);
    }
  }

  // === AGENTS ===

  /// Récupérer la liste des agents
  Future<ApiResponse<List<Agent>>> getAgents({
    int? page,
    int? limit,
    String? specialization,
  }) async {
    try {
      final response = await _dio.get('/agents', queryParameters: {
        if (limit != null) 'limit': limit,
        if (specialization != null) 'specialization': specialization,
      });
      return _parseListResponse<Agent>(
        response.data,
        listKey: 'agents',
        fromJson: (json) => Agent.fromJson(json),
      );
    } catch (e) {
      return _handleError<List<Agent>>(e);
    }
  }

  /// Récupérer un agent par ID
  Future<ApiResponse<Agent>> getAgent(String agentId) async {
    try {
      final response = await _dio.get('/agents/$agentId');
      return _parseObjectResponse<Agent>(
        response.data,
        objectKey: 'agent',
        fromJson: (json) => Agent.fromJson(json),
      );
    } catch (e) {
      return _handleError<Agent>(e);
    }
  }

  // === VISITES ===

  /// Récupérer la liste des visites
  Future<ApiResponse<List<Visit>>> getVisits({
    int? page,
    int? limit,
    String? status,
  }) async {
    try {
      final response = await _dio.get('/visits');
      return _parseListResponse<Visit>(
        response.data,
        listKey: 'visits',
        fromJson: (json) => Visit.fromJson(json),
      );
    } catch (e) {
      return _handleError<List<Visit>>(e);
    }
  }

  /// Demander une visite
  Future<ApiResponse<Visit>> requestVisit({
    required String propertyId,
    required String agentId,
    required String clientName,
    required String clientPhone,
    required String clientEmail,
    required DateTime scheduledDate,
    String? notes,
  }) async {
    try {
      // Backend SWA: VisitCreate accepte property_id, scheduled_date, notes.
      final response = await _dio.post('/visits', data: {
        'property_id': propertyId,
        'scheduled_date': scheduledDate.toIso8601String(),
        if (notes != null) 'notes': notes,
      });
      return _parseObjectResponse<Visit>(
        response.data,
        objectKey: 'visit',
        fromJson: (json) => Visit.fromJson(json),
      );
    } catch (e) {
      return _handleError<Visit>(e);
    }
  }

  /// Annuler une visite
  Future<ApiResponse<bool>> cancelVisit(String visitId, {String? reason}) async {
    try {
      final response = await _dio.put('/visits/$visitId', data: {
        'status': 'cancelled',
        if (reason != null && reason.trim().isNotEmpty) 'notes': reason.trim(),
      });
      return _parseSuccessOnly(response.data);
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  /// Ajouter un feedback à une visite
  Future<ApiResponse<Visit>> addVisitFeedback(String visitId, {
    required double rating,
    required String comment,
  }) async {
    try {
      final response = await _dio.put('/visits/$visitId', data: {
        'feedback': {
          'rating': rating,
          'comment': comment,
        },
      });
      return _parseObjectResponse<Visit>(
        response.data,
        objectKey: 'visit',
        fromJson: (json) => Visit.fromJson(json),
      );
    } catch (e) {
      return _handleError<Visit>(e);
    }
  }

  // === ANALYTICS ===

  /// Récupérer les analytics générales
  Future<ApiResponse<SwaAnalytics>> getAnalytics() async {
    try {
      final response = await _dio.get('/analytics');
      return ApiResponse.fromJson(
        response.data,
        (data) => SwaAnalytics.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      return _handleError<SwaAnalytics>(e);
    }
  }

  /// Récupérer les analytics d'une propriété
  Future<ApiResponse<PropertyAnalytics>> getPropertyAnalytics(String propertyId) async {
    try {
      final response = await _dio.get('/properties/$propertyId/analytics');
      return ApiResponse.fromJson(
        response.data,
        (data) => PropertyAnalytics.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      return _handleError<PropertyAnalytics>(e);
    }
  }

  /// Tracker une vue de propriété
  Future<ApiResponse<bool>> trackPropertyView(String propertyId) async {
    try {
      final response = await _dio.post('/properties/$propertyId/track-view');
      return ApiResponse.fromJson(
        response.data,
        (data) => data as bool,
      );
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  /// Tracker une demande de contact
  Future<ApiResponse<bool>> trackPropertyInquiry(String propertyId) async {
    try {
      final response = await _dio.post('/properties/$propertyId/track-inquiry');
      return ApiResponse.fromJson(
        response.data,
        (data) => data as bool,
      );
    } catch (e) {
      return _handleError<bool>(e);
    }
  }

  // === MÉTHODES UTILITAIRES ===

  /// Construire les paramètres de requête
  Map<String, dynamic> _buildQueryParams(PropertySearchParams? params) {
    if (params == null) return {};
    
    final queryParams = <String, dynamic>{};
    
    if (params.query != null) queryParams['search'] = params.query;
    if (params.type != null) queryParams['property_type'] = params.type!.name;
    if (params.status != null) queryParams['status'] = params.status!.name;
    if (params.transaction != null) queryParams['transaction'] = params.transaction!.name;
    if (params.minPrice != null) queryParams['min_price'] = params.minPrice;
    if (params.maxPrice != null) queryParams['max_price'] = params.maxPrice;
    if (params.minArea != null) queryParams['min_area'] = params.minArea;
    if (params.maxArea != null) queryParams['max_area'] = params.maxArea;
    if (params.minBedrooms != null) queryParams['bedrooms'] = params.minBedrooms;
    if (params.minBathrooms != null) queryParams['bathrooms'] = params.minBathrooms;
    if (params.city != null) queryParams['city'] = params.city;
    if (params.features != null) queryParams['features'] = params.features;
    if (params.isPromoted != null) queryParams['isPromoted'] = params.isPromoted;
    if (params.sortBy != null) queryParams['sortBy'] = params.sortBy;
    if (params.sortOrder != null) queryParams['sortOrder'] = params.sortOrder;
    if (params.page != null) queryParams['page'] = params.page;
    if (params.limit != null) queryParams['limit'] = params.limit;
    
    return queryParams;
  }

  /// Gérer les erreurs
  ApiResponse<T> _handleError<T>(dynamic error) {
    String message = 'Une erreur est survenue';
    
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          message = 'Timeout de connexion';
          break;
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 401) {
            message = 'Non autorisé';
          } else if (statusCode == 403) {
            message = 'Accès interdit';
          } else if (statusCode == 404) {
            message = 'Ressource non trouvée';
          } else if (statusCode == 500) {
            message = 'Erreur serveur';
          } else {
            message = 'Erreur HTTP $statusCode';
          }
          break;
        case DioExceptionType.cancel:
          message = 'Requête annulée';
          break;
        case DioExceptionType.connectionError:
          message = 'Erreur de connexion';
          break;
        default:
          message = 'Erreur réseau';
      }
    }
    
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
    );
  }

  /// Mettre à jour le token d'authentification
  void updateAuthToken(String? token) {
    _authToken = token;
    if (_authToken != null) {
      _dio.options.headers['Authorization'] = 'Bearer $_authToken';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  /// Récupérer l'instance Dio pour les requêtes personnalisées
  Dio get dio => _dio;
}
