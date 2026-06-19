// Modèles de données pour l'application SWA Flutter
import 'package:json_annotation/json_annotation.dart';

part 'swa_models.g.dart';

// === TYPES DE PROPRIÉTÉS ===
enum PropertyType {
  @JsonValue('apartment')
  apartment,
  @JsonValue('house')
  house,
  @JsonValue('villa')
  villa,
  @JsonValue('studio')
  studio,
  @JsonValue('commercial')
  commercial,
  @JsonValue('land')
  land,
}

enum PropertyStatus {
  @JsonValue('for_sale')
  forSale,
  @JsonValue('for_rent')
  forRent,
  @JsonValue('sold')
  sold,
  @JsonValue('rented')
  rented,
  @JsonValue('pending')
  pending,
  @JsonValue('available')
  available,
  @JsonValue('unavailable')
  unavailable,
}

enum PropertyTransaction {
  @JsonValue('sale')
  sale,
  @JsonValue('rent')
  rent,
}

// === MODÈLE PROPRIÉTÉ ===
@JsonSerializable()
class Property {
  final String id;
  final String title;
  final String description;
  final PropertyType type;
  final PropertyStatus status;
  final PropertyTransaction transaction;
  final double price;
  @JsonKey(name: 'original_price')
  final double? originalPrice;
  final String currency;
  final double area;
  final int bedrooms;
  final int bathrooms;
  final Location location;
  final List<String> images;
  @JsonKey(defaultValue: <String>[]) 
  final List<String> videos;
  final List<String> features;
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  @JsonKey(name: 'is_promoted')
  final bool isPromoted;
  @JsonKey(name: 'discount_percentage')
  final double? discountPercentage;
  @JsonKey(name: 'agent_id')
  final String? agentId;
  @JsonKey(name: 'agent_name')
  final String? agentName;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'view_count')
  final int viewCount;
  @JsonKey(name: 'favorite_count')
  final int favoriteCount;
  @JsonKey(name: 'contact_count')
  final int contactCount;
  // Distance (km) renvoyée par l'API lors d'une recherche par rayon géo.
  @JsonKey(name: 'distance_km')
  final double? distanceKm;

  const Property({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.transaction,
    required this.price,
    this.originalPrice,
    required this.currency,
    required this.area,
    required this.bedrooms,
    required this.bathrooms,
    required this.location,
    required this.images,
    required this.videos,
    required this.features,
    required this.isAvailable,
    this.isPromoted = false,
    this.discountPercentage,
    this.agentId,
    this.agentName,
    required this.ownerId,
    this.createdAt,
    this.updatedAt,
    this.viewCount = 0,
    this.favoriteCount = 0,
    this.contactCount = 0,
    this.distanceKm,
  });

  factory Property.fromJson(Map<String, dynamic> json) => _$PropertyFromJson(json);
  Map<String, dynamic> toJson() => _$PropertyToJson(this);

  // Méthodes utilitaires
  String get typeLabel {
    switch (type) {
      case PropertyType.apartment: return 'Appartement';
      case PropertyType.house: return 'Maison';
      case PropertyType.villa: return 'Villa';
      case PropertyType.studio: return 'Studio';
      case PropertyType.commercial: return 'Commercial';
      case PropertyType.land: return 'Terrain';
    }
  }

  String get statusLabel {
    switch (status) {
      case PropertyStatus.forSale: return 'À vendre';
      case PropertyStatus.forRent: return 'À louer';
      case PropertyStatus.sold: return 'Vendue';
      case PropertyStatus.rented: return 'Louée';
      case PropertyStatus.pending: return 'En attente';
      case PropertyStatus.available: return 'Disponible';
      case PropertyStatus.unavailable: return 'Indisponible';
    }
  }

  String get transactionLabel {
    switch (transaction) {
      case PropertyTransaction.sale: return 'Vente';
      case PropertyTransaction.rent: return 'Location';
    }
  }

  String get formattedPrice {
    return '${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},'
    )} $currency';
  }

  String get shortDescription {
    return description.length > 100 
      ? '${description.substring(0, 100)}...' 
      : description;
  }

  /// Distance formatée (ex: "950 m", "2.0 km") quand disponible.
  String? get formattedDistance {
    final d = distanceKm;
    if (d == null) return null;
    if (d < 1) return '${(d * 1000).round()} m';
    return '${d.toStringAsFixed(1)} km';
  }
}

// === MODÈLE LOCALISATION ===
@JsonSerializable()
class Location {
  final String address;
  final String city;
  final String? state;
  final String country;
  @JsonKey(name: 'postal_code')
  final String? postalCode;
  final String? zone;
  final GeoPoint? coordinates;

  const Location({
    this.address = '',
    this.city = '',
    this.state,
    this.country = '',
    this.postalCode,
    this.zone,
    this.coordinates,
  });

  factory Location.fromJson(Map<String, dynamic> json) => _$LocationFromJson(json);
  Map<String, dynamic> toJson() => _$LocationToJson(this);

  String get fullAddress {
    final parts = <String>[address];
    if (zone != null && zone!.trim().isNotEmpty) parts.add(zone!.trim());
    parts.add(city);
    return parts.join(', ');
  }
}

@JsonSerializable()
class GeoPoint {
  final double latitude;
  final double longitude;
  final double? accuracy;

  const GeoPoint({
    required this.latitude,
    required this.longitude,
    this.accuracy,
  });

  factory GeoPoint.fromJson(Map<String, dynamic> json) => _$GeoPointFromJson(json);
  Map<String, dynamic> toJson() => _$GeoPointToJson(this);
}

// === MODÈLE ANALYTICS ===
@JsonSerializable()
class PropertyAnalytics {
  final int views;
  final int inquiries;
  final int favorites;
  final int shares;
  final double rating;
  final int reviewCount;
  final DateTime lastViewed;

  const PropertyAnalytics({
    required this.views,
    required this.inquiries,
    required this.favorites,
    required this.shares,
    required this.rating,
    required this.reviewCount,
    required this.lastViewed,
  });

  factory PropertyAnalytics.fromJson(Map<String, dynamic> json) => _$PropertyAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$PropertyAnalyticsToJson(this);
}

// === MODÈLE ESPACE IMMOBILIER ===
@JsonSerializable()
class RealEstateSpace {
  @JsonKey(name: '_id')
  final String id;
  final String name;
  final String description;
  final String type; // 'particulier', 'agence', 'entreprise'
  final String? profileImage;
  final String? coverImage;
  final ContactInfo contactInfo;
  final SocialMedia socialMedia;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SpaceStats stats;

  const RealEstateSpace({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.profileImage,
    this.coverImage,
    required this.contactInfo,
    required this.socialMedia,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.stats,
  });

  factory RealEstateSpace.fromJson(Map<String, dynamic> json) => _$RealEstateSpaceFromJson(json);
  Map<String, dynamic> toJson() => _$RealEstateSpaceToJson(this);

  String get typeLabel {
    switch (type) {
      case 'particulier': return 'Particulier';
      case 'agence': return 'Agence';
      case 'entreprise': return 'Entreprise';
      default: return 'Autre';
    }
  }
}

// === MODÈLE INFORMATIONS DE CONTACT ===
@JsonSerializable()
class ContactInfo {
  final String phone;
  final String? whatsapp;
  final String email;
  final String? address;
  final String? city;
  final String? country;

  const ContactInfo({
    required this.phone,
    this.whatsapp,
    required this.email,
    this.address,
    this.city,
    this.country,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) => _$ContactInfoFromJson(json);
  Map<String, dynamic> toJson() => _$ContactInfoToJson(this);
}

// === MODÈLE RÉSEAUX SOCIAUX ===
@JsonSerializable()
class SocialMedia {
  final String? website;
  final String? facebook;
  final String? instagram;
  final String? linkedin;

  const SocialMedia({
    this.website,
    this.facebook,
    this.instagram,
    this.linkedin,
  });

  factory SocialMedia.fromJson(Map<String, dynamic> json) => _$SocialMediaFromJson(json);
  Map<String, dynamic> toJson() => _$SocialMediaToJson(this);
}

// === MODÈLE STATISTIQUES D'ESPACE ===
@JsonSerializable()
class SpaceStats {
  final int totalProperties;
  final int soldProperties;
  final int rentedProperties;
  final int totalViews;
  final int totalContacts;

  const SpaceStats({
    required this.totalProperties,
    required this.soldProperties,
    required this.rentedProperties,
    required this.totalViews,
    required this.totalContacts,
  });

  factory SpaceStats.fromJson(Map<String, dynamic> json) => _$SpaceStatsFromJson(json);
  Map<String, dynamic> toJson() => _$SpaceStatsToJson(this);
}

// === MODÈLE AGENT IMMOBILIER ===
@JsonSerializable()
class Agent {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? avatar;
  @JsonKey(defaultValue: <String>[], name: 'specializations')
  final List<String> specializations;
  @JsonKey(name: 'owner_id')
  final String? ownerId;
  @JsonKey(name: 'cover_image')
  final String? coverImage;
  @JsonKey(name: 'is_verified')
  final bool isVerified;
  @JsonKey(name: 'total_properties')
  final int totalProperties;
  @JsonKey(name: 'is_online', defaultValue: false)
  final bool isOnline;
  @JsonKey(name: 'last_seen')
  final DateTime? lastSeen;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const Agent({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.avatar,
    required this.specializations,
    this.ownerId,
    this.coverImage,
    this.isVerified = false,
    this.totalProperties = 0,
    this.isOnline = false,
    this.lastSeen,
    this.createdAt,
    this.updatedAt,
  });

  factory Agent.fromJson(Map<String, dynamic> json) => _$AgentFromJson(json);
  Map<String, dynamic> toJson() => _$AgentToJson(this);
}

// === MODÈLE VISITE ===
@JsonSerializable()
class Visit {
  @JsonKey(name: 'id')
  final String id;
  @JsonKey(name: 'property_id')
  final String propertyId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'agent_id')
  final String? agentId;
  @JsonKey(name: 'scheduled_date')
  final DateTime scheduledDate;
  final String status;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const Visit({
    required this.id,
    required this.propertyId,
    required this.scheduledDate,
    required this.userId,
    this.agentId,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Visit.fromJson(Map<String, dynamic> json) => _$VisitFromJson(json);
  Map<String, dynamic> toJson() => _$VisitToJson(this);

  // Méthode copyWith pour la mise à jour
  Visit copyWith({
    String? id,
    String? propertyId,
    String? userId,
    String? agentId,
    DateTime? scheduledDate,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Visit(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      userId: userId ?? this.userId,
      agentId: agentId ?? this.agentId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'scheduled': return 'Programmée';
      case 'completed': return 'Terminée';
      case 'cancelled': return 'Annulée';
      case 'rescheduled': return 'Reprogrammée';
      default: return 'Inconnue';
    }
  }
}

// === MODÈLE FEEDBACK DE VISITE ===
@JsonSerializable()
class VisitFeedback {
  final double rating;
  final String comment;
  final DateTime createdAt;

  const VisitFeedback({
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory VisitFeedback.fromJson(Map<String, dynamic> json) => _$VisitFeedbackFromJson(json);
  Map<String, dynamic> toJson() => _$VisitFeedbackToJson(this);
}

// === MODÈLE NOTIFICATION ===
class Notification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  const Notification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data,
  });

  // Méthode copyWith pour la mise à jour
  Notification copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    Map<String, dynamic>? data,
  }) {
    return Notification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      data: data ?? this.data,
    );
  }
}

// === MODÈLE PARAMÈTRES DE RECHERCHE ===
@JsonSerializable()
class PropertySearchParams {
  final String? query;
  final PropertyType? type;
  final List<PropertyType>? propertyTypes;
  final PropertyStatus? status;
  final PropertyTransaction? transaction;
  final double? minPrice;
  final double? maxPrice;
  final double? minArea;
  final double? maxArea;
  final int? minBedrooms;
  final int? maxBedrooms;
  final int? minBathrooms;
  final int? maxBathrooms;
  final String? city;
  final String? neighborhood;
  final List<String>? features;
  final bool? isPromoted;
  final String? sortBy;
  final String? sortOrder;
  @JsonKey(name: 'agent_id')
  final String? agentId;
  // Recherche par rayon géographique.
  final double? lat;
  final double? lng;
  @JsonKey(name: 'radius_km')
  final double? radiusKm;
  final int page;
  final int limit;

  const PropertySearchParams({
    this.query,
    this.type,
    this.propertyTypes,
    this.status,
    this.transaction,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.maxArea,
    this.minBedrooms,
    this.maxBedrooms,
    this.minBathrooms,
    this.maxBathrooms,
    this.city,
    this.neighborhood,
    this.features,
    this.isPromoted,
    this.sortBy,
    this.sortOrder,
    this.agentId,
    this.lat,
    this.lng,
    this.radiusKm,
    this.page = 1,
    this.limit = 20,
  });

  /// Vrai si les trois paramètres géo sont fournis (sinon l'API renvoie 400).
  bool get hasGeoSearch => lat != null && lng != null && radiusKm != null;

  factory PropertySearchParams.fromJson(Map<String, dynamic> json) => _$PropertySearchParamsFromJson(json);
  Map<String, dynamic> toJson() => _$PropertySearchParamsToJson(this);

  PropertySearchParams copyWith({
    String? query,
    PropertyType? type,
    List<PropertyType>? propertyTypes,
    PropertyStatus? status,
    PropertyTransaction? transaction,
    double? minPrice,
    double? maxPrice,
    double? minArea,
    double? maxArea,
    int? minBedrooms,
    int? maxBedrooms,
    int? minBathrooms,
    int? maxBathrooms,
    String? city,
    String? neighborhood,
    List<String>? features,
    bool? isPromoted,
    String? sortBy,
    String? sortOrder,
    String? agentId,
    double? lat,
    double? lng,
    double? radiusKm,
    int? page,
    int? limit,
  }) {
    return PropertySearchParams(
      query: query ?? this.query,
      type: type ?? this.type,
      propertyTypes: propertyTypes ?? this.propertyTypes,
      status: status ?? this.status,
      transaction: transaction ?? this.transaction,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minArea: minArea ?? this.minArea,
      maxArea: maxArea ?? this.maxArea,
      minBedrooms: minBedrooms ?? this.minBedrooms,
      maxBedrooms: maxBedrooms ?? this.maxBedrooms,
      minBathrooms: minBathrooms ?? this.minBathrooms,
      maxBathrooms: maxBathrooms ?? this.maxBathrooms,
      city: city ?? this.city,
      neighborhood: neighborhood ?? this.neighborhood,
      features: features ?? this.features,
      isPromoted: isPromoted ?? this.isPromoted,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
      agentId: agentId ?? this.agentId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radiusKm: radiusKm ?? this.radiusKm,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  /// Retourne une copie sans les paramètres géo (recherche "normale").
  PropertySearchParams withoutGeo() {
    return PropertySearchParams(
      query: query,
      type: type,
      propertyTypes: propertyTypes,
      status: status,
      transaction: transaction,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minArea: minArea,
      maxArea: maxArea,
      minBedrooms: minBedrooms,
      maxBedrooms: maxBedrooms,
      minBathrooms: minBathrooms,
      maxBathrooms: maxBathrooms,
      city: city,
      neighborhood: neighborhood,
      features: features,
      isPromoted: isPromoted,
      sortBy: sortBy,
      sortOrder: sortOrder,
      agentId: agentId,
      page: 1,
      limit: limit,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PropertySearchParams &&
        other.query == query &&
        other.type == type &&
        other.transaction == transaction &&
        other.city == city &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        other.minBedrooms == minBedrooms &&
        other.isPromoted == isPromoted &&
        other.agentId == agentId &&
        other.lat == lat &&
        other.lng == lng &&
        other.radiusKm == radiusKm &&
        other.page == page &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(
        query, type, transaction, city,
        minPrice, maxPrice, minBedrooms, isPromoted,
        agentId, lat, lng, radiusKm, page, limit,
      );
}

// === MODÈLE RÉPONSE API ===
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final List<String>? errors;
  final PaginationInfo? pagination;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
    this.pagination,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      errors: json['errors']?.cast<String>(),
      pagination: json['pagination'] != null ? PaginationInfo.fromJson(json['pagination']) : null,
    );
  }
}

// === MÉTA PAGINATION (bloc renvoyé par l'API SWA) ===
/// Lit le bloc de pagination renvoyé par l'API SWA
/// (`total`, `total_pages`, `has_more`, `page`, `limit`) qu'il soit à plat dans
/// la réponse ou imbriqué sous une clé `pagination`. Les champs manquants sont
/// recalculés afin de rester robuste face aux variantes du backend.
class PageMeta {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasMore;

  const PageMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasMore,
  });

  factory PageMeta.fromResponse(
    Map<String, dynamic> response, {
    required int fallbackPage,
    required int fallbackLimit,
    required int itemCount,
  }) {
    // Le bloc peut être imbriqué sous "pagination" ou à plat dans la réponse.
    final nested = response['pagination'];
    final Map<String, dynamic> src =
        nested is Map<String, dynamic> ? nested : response;

    int? asInt(dynamic v) =>
        v is num ? v.toInt() : (v is String ? int.tryParse(v) : null);

    final page = asInt(src['page']) ?? fallbackPage;
    final limit = asInt(src['limit']) ?? fallbackLimit;
    final total = asInt(src['total']) ?? itemCount;
    final totalPages = asInt(src['total_pages']) ??
        asInt(src['totalPages']) ??
        (limit > 0 ? ((total + limit - 1) ~/ limit) : 1);

    final dynamic rawHasMore = src['has_more'] ?? src['hasMore'] ?? src['hasNext'];
    final hasMore = rawHasMore is bool ? rawHasMore : page < totalPages;

    return PageMeta(
      page: page,
      limit: limit,
      total: total,
      totalPages: totalPages,
      hasMore: hasMore,
    );
  }
}

// === MODÈLE PAGINATION ===
@JsonSerializable()
class PaginationInfo {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;

  const PaginationInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) => _$PaginationInfoFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationInfoToJson(this);
}

// === MODÈLE ANALYTICS GÉNÉRALES ===
@JsonSerializable()
class SwaAnalytics {
  final int totalProperties;
  final int totalViews;
  final int totalInquiries;
  final double conversionRate;
  final List<TopProperty> topProperties;
  final List<MonthlyStats> monthlyStats;

  const SwaAnalytics({
    required this.totalProperties,
    required this.totalViews,
    required this.totalInquiries,
    required this.conversionRate,
    required this.topProperties,
    required this.monthlyStats,
  });

  factory SwaAnalytics.fromJson(Map<String, dynamic> json) => _$SwaAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$SwaAnalyticsToJson(this);
}

// === MODÈLE PROPRIÉTÉ TOP ===
@JsonSerializable()
class TopProperty {
  final String id;
  final String title;
  final int views;

  const TopProperty({
    required this.id,
    required this.title,
    required this.views,
  });

  factory TopProperty.fromJson(Map<String, dynamic> json) => _$TopPropertyFromJson(json);
  Map<String, dynamic> toJson() => _$TopPropertyToJson(this);
}

// === MODÈLE STATISTIQUES MENSUELLES ===
@JsonSerializable()
class MonthlyStats {
  final String month;
  final int properties;
  final int views;
  final int inquiries;

  const MonthlyStats({
    required this.month,
    required this.properties,
    required this.views,
    required this.inquiries,
  });

  factory MonthlyStats.fromJson(Map<String, dynamic> json) => _$MonthlyStatsFromJson(json);
  Map<String, dynamic> toJson() => _$MonthlyStatsToJson(this);
}

// === MODÈLE DONNÉES DE GRAPHIQUE ===
class SwaChartData {
  final String label;
  final double value;

  const SwaChartData({
    required this.label,
    required this.value,
  });
}

// === MODÈLE ÉLÉMENT DE STATISTIQUE ===
class SwaStatItem {
  final String label;
  final String value;

  const SwaStatItem({
    required this.label,
    required this.value,
  });
}
