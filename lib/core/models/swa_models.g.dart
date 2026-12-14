// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swa_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Property _$PropertyFromJson(Map<String, dynamic> json) => Property(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: $enumDecode(_$PropertyTypeEnumMap, json['type']),
      status: $enumDecode(_$PropertyStatusEnumMap, json['status']),
      transaction:
          $enumDecode(_$PropertyTransactionEnumMap, json['transaction']),
      price: (json['price'] as num).toDouble(),
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      currency: json['currency'] as String,
      area: (json['area'] as num).toDouble(),
      bedrooms: (json['bedrooms'] as num).toInt(),
      bathrooms: (json['bathrooms'] as num).toInt(),
      location: Location.fromJson(json['location'] as Map<String, dynamic>),
      images:
          (json['images'] as List<dynamic>).map((e) => e as String).toList(),
      videos: (json['videos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      features:
          (json['features'] as List<dynamic>).map((e) => e as String).toList(),
      isAvailable: json['is_available'] as bool,
      isPromoted: json['is_promoted'] as bool? ?? false,
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble(),
      agentId: json['agent_id'] as String?,
      agentName: json['agent_name'] as String?,
      ownerId: json['owner_id'] as String,
      ownerType: json['owner_type'] as String? ?? 'user',
      partnerId: json['partner_id'] as String?,
      isSikaProperty: json['is_sika_property'] as bool? ?? false,
      isPartnerProperty: json['is_partner_property'] as bool? ?? false,
      sikaBadge: json['sika_badge'] as String?,
      partnerBadge: json['partner_badge'] as String?,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      favoriteCount: (json['favorite_count'] as num?)?.toInt() ?? 0,
      contactCount: (json['contact_count'] as num?)?.toInt() ?? 0,
      isLive: json['is_live'] as bool? ?? false,
      liveVisitId: json['live_visit_id'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$PropertyToJson(Property instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'type': _$PropertyTypeEnumMap[instance.type]!,
      'status': _$PropertyStatusEnumMap[instance.status]!,
      'transaction': _$PropertyTransactionEnumMap[instance.transaction]!,
      'price': instance.price,
      'original_price': instance.originalPrice,
      'currency': instance.currency,
      'area': instance.area,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'location': instance.location,
      'images': instance.images,
      'videos': instance.videos,
      'features': instance.features,
      'is_available': instance.isAvailable,
      'is_promoted': instance.isPromoted,
      'discount_percentage': instance.discountPercentage,
      'agent_id': instance.agentId,
      'agent_name': instance.agentName,
      'owner_id': instance.ownerId,
      'owner_type': instance.ownerType,
      'partner_id': instance.partnerId,
      'is_sika_property': instance.isSikaProperty,
      'is_partner_property': instance.isPartnerProperty,
      'sika_badge': instance.sikaBadge,
      'partner_badge': instance.partnerBadge,
      'view_count': instance.viewCount,
      'favorite_count': instance.favoriteCount,
      'contact_count': instance.contactCount,
      'is_live': instance.isLive,
      'live_visit_id': instance.liveVisitId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$PropertyTypeEnumMap = {
  PropertyType.apartment: 'apartment',
  PropertyType.house: 'house',
  PropertyType.villa: 'villa',
  PropertyType.studio: 'studio',
  PropertyType.commercial: 'commercial',
  PropertyType.land: 'land',
};

const _$PropertyStatusEnumMap = {
  PropertyStatus.forSale: 'for_sale',
  PropertyStatus.forRent: 'for_rent',
  PropertyStatus.sold: 'sold',
  PropertyStatus.rented: 'rented',
  PropertyStatus.pending: 'pending',
  PropertyStatus.available: 'available',
  PropertyStatus.unavailable: 'unavailable',
  PropertyStatus.underContract: 'under_contract',
  PropertyStatus.reserved: 'reserved',
};

const _$PropertyTransactionEnumMap = {
  PropertyTransaction.sale: 'sale',
  PropertyTransaction.rent: 'rent',
};

Location _$LocationFromJson(Map<String, dynamic> json) => Location(
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String?,
      country: json['country'] as String? ?? '',
      postalCode: json['postal_code'] as String?,
      zone: json['zone'] as String?,
      coordinates: json['coordinates'] == null
          ? null
          : GeoPoint.fromJson(json['coordinates'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LocationToJson(Location instance) => <String, dynamic>{
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'postal_code': instance.postalCode,
      'zone': instance.zone,
      'coordinates': instance.coordinates,
    };

GeoPoint _$GeoPointFromJson(Map<String, dynamic> json) => GeoPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$GeoPointToJson(GeoPoint instance) => <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'accuracy': instance.accuracy,
    };

PropertyAnalytics _$PropertyAnalyticsFromJson(Map<String, dynamic> json) =>
    PropertyAnalytics(
      views: (json['views'] as num).toInt(),
      inquiries: (json['inquiries'] as num).toInt(),
      favorites: (json['favorites'] as num).toInt(),
      shares: (json['shares'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: (json['reviewCount'] as num).toInt(),
      lastViewed: DateTime.parse(json['lastViewed'] as String),
    );

Map<String, dynamic> _$PropertyAnalyticsToJson(PropertyAnalytics instance) =>
    <String, dynamic>{
      'views': instance.views,
      'inquiries': instance.inquiries,
      'favorites': instance.favorites,
      'shares': instance.shares,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'lastViewed': instance.lastViewed.toIso8601String(),
    };

RealEstateSpace _$RealEstateSpaceFromJson(Map<String, dynamic> json) =>
    RealEstateSpace(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
      profileImage: json['profileImage'] as String?,
      coverImage: json['coverImage'] as String?,
      contactInfo:
          ContactInfo.fromJson(json['contactInfo'] as Map<String, dynamic>),
      socialMedia:
          SocialMedia.fromJson(json['socialMedia'] as Map<String, dynamic>),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      stats: SpaceStats.fromJson(json['stats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RealEstateSpaceToJson(RealEstateSpace instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'type': instance.type,
      'profileImage': instance.profileImage,
      'coverImage': instance.coverImage,
      'contactInfo': instance.contactInfo,
      'socialMedia': instance.socialMedia,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'stats': instance.stats,
    };

ContactInfo _$ContactInfoFromJson(Map<String, dynamic> json) => ContactInfo(
      phone: json['phone'] as String,
      whatsapp: json['whatsapp'] as String?,
      email: json['email'] as String,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
    );

Map<String, dynamic> _$ContactInfoToJson(ContactInfo instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'whatsapp': instance.whatsapp,
      'email': instance.email,
      'address': instance.address,
      'city': instance.city,
      'country': instance.country,
    };

SocialMedia _$SocialMediaFromJson(Map<String, dynamic> json) => SocialMedia(
      website: json['website'] as String?,
      facebook: json['facebook'] as String?,
      instagram: json['instagram'] as String?,
      linkedin: json['linkedin'] as String?,
    );

Map<String, dynamic> _$SocialMediaToJson(SocialMedia instance) =>
    <String, dynamic>{
      'website': instance.website,
      'facebook': instance.facebook,
      'instagram': instance.instagram,
      'linkedin': instance.linkedin,
    };

SpaceStats _$SpaceStatsFromJson(Map<String, dynamic> json) => SpaceStats(
      totalProperties: (json['totalProperties'] as num).toInt(),
      soldProperties: (json['soldProperties'] as num).toInt(),
      rentedProperties: (json['rentedProperties'] as num).toInt(),
      totalViews: (json['totalViews'] as num).toInt(),
      totalContacts: (json['totalContacts'] as num).toInt(),
    );

Map<String, dynamic> _$SpaceStatsToJson(SpaceStats instance) =>
    <String, dynamic>{
      'totalProperties': instance.totalProperties,
      'soldProperties': instance.soldProperties,
      'rentedProperties': instance.rentedProperties,
      'totalViews': instance.totalViews,
      'totalContacts': instance.totalContacts,
    };

Agent _$AgentFromJson(Map<String, dynamic> json) => Agent(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      avatar: json['avatar'] as String?,
      specializations: (json['specializations'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      ownerId: json['owner_id'] as String?,
      coverImage: json['cover_image'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      totalProperties: (json['total_properties'] as num?)?.toInt() ?? 0,
      isOnline: json['is_online'] as bool? ?? false,
      lastSeen: json['last_seen'] == null
          ? null
          : DateTime.parse(json['last_seen'] as String),
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      propertiesCount: (json['properties_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$AgentToJson(Agent instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'avatar': instance.avatar,
      'specializations': instance.specializations,
      'owner_id': instance.ownerId,
      'cover_image': instance.coverImage,
      'is_verified': instance.isVerified,
      'total_properties': instance.totalProperties,
      'is_online': instance.isOnline,
      'last_seen': instance.lastSeen?.toIso8601String(),
      'review_count': instance.reviewCount,
      'properties_count': instance.propertiesCount,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

Visit _$VisitFromJson(Map<String, dynamic> json) => Visit(
      id: json['id'] as String,
      propertyId: json['property_id'] as String,
      scheduledDate: DateTime.parse(json['scheduled_date'] as String),
      userId: json['user_id'] as String,
      agentId: json['agent_id'] as String?,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      keysDeliveryStatus: json['keys_delivery_status']?.toString(),
      keysDeliveryUpdatedAt: json['keys_delivery_updated_at']?.toString(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$VisitToJson(Visit instance) => <String, dynamic>{
      'id': instance.id,
      'property_id': instance.propertyId,
      'user_id': instance.userId,
      'agent_id': instance.agentId,
      'scheduled_date': instance.scheduledDate.toIso8601String(),
      'status': instance.status,
      'notes': instance.notes,
      'keys_delivery_status': instance.keysDeliveryStatus,
      'keys_delivery_updated_at': instance.keysDeliveryUpdatedAt,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

VisitFeedback _$VisitFeedbackFromJson(Map<String, dynamic> json) =>
    VisitFeedback(
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$VisitFeedbackToJson(VisitFeedback instance) =>
    <String, dynamic>{
      'rating': instance.rating,
      'comment': instance.comment,
      'createdAt': instance.createdAt.toIso8601String(),
    };

PropertySearchParams _$PropertySearchParamsFromJson(
        Map<String, dynamic> json) =>
    PropertySearchParams(
      query: json['query'] as String?,
      type: $enumDecodeNullable(_$PropertyTypeEnumMap, json['type']),
      propertyTypes: (json['propertyTypes'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$PropertyTypeEnumMap, e))
          .toList(),
      status: $enumDecodeNullable(_$PropertyStatusEnumMap, json['status']),
      transaction: $enumDecodeNullable(
          _$PropertyTransactionEnumMap, json['transaction']),
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      minArea: (json['minArea'] as num?)?.toDouble(),
      maxArea: (json['maxArea'] as num?)?.toDouble(),
      minBedrooms: (json['minBedrooms'] as num?)?.toInt(),
      maxBedrooms: (json['maxBedrooms'] as num?)?.toInt(),
      minBathrooms: (json['minBathrooms'] as num?)?.toInt(),
      maxBathrooms: (json['maxBathrooms'] as num?)?.toInt(),
      city: json['city'] as String?,
      neighborhood: json['neighborhood'] as String?,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      isPromoted: json['isPromoted'] as bool?,
      sortBy: json['sortBy'] as String?,
      sortOrder: json['sortOrder'] as String?,
      agentId: json['agent_id'] as String?,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );

Map<String, dynamic> _$PropertySearchParamsToJson(
        PropertySearchParams instance) =>
    <String, dynamic>{
      'query': instance.query,
      'type': _$PropertyTypeEnumMap[instance.type],
      'propertyTypes': instance.propertyTypes
          ?.map((e) => _$PropertyTypeEnumMap[e]!)
          .toList(),
      'status': _$PropertyStatusEnumMap[instance.status],
      'transaction': _$PropertyTransactionEnumMap[instance.transaction],
      'minPrice': instance.minPrice,
      'maxPrice': instance.maxPrice,
      'minArea': instance.minArea,
      'maxArea': instance.maxArea,
      'minBedrooms': instance.minBedrooms,
      'maxBedrooms': instance.maxBedrooms,
      'minBathrooms': instance.minBathrooms,
      'maxBathrooms': instance.maxBathrooms,
      'city': instance.city,
      'neighborhood': instance.neighborhood,
      'features': instance.features,
      'isPromoted': instance.isPromoted,
      'sortBy': instance.sortBy,
      'sortOrder': instance.sortOrder,
      'agent_id': instance.agentId,
      'page': instance.page,
      'limit': instance.limit,
    };

ApiResponse<T> _$ApiResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    ApiResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: _$nullableGenericFromJson(json['data'], fromJsonT),
      errors:
          (json['errors'] as List<dynamic>?)?.map((e) => e as String).toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationInfo.fromJson(json['pagination'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ApiResponseToJson<T>(
  ApiResponse<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': _$nullableGenericToJson(instance.data, toJsonT),
      'errors': instance.errors,
      'pagination': instance.pagination,
    };

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) =>
    input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) =>
    input == null ? null : toJson(input);

PaginationInfo _$PaginationInfoFromJson(Map<String, dynamic> json) =>
    PaginationInfo(
      page: (json['page'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      hasNext: json['hasNext'] as bool,
      hasPrev: json['hasPrev'] as bool,
    );

Map<String, dynamic> _$PaginationInfoToJson(PaginationInfo instance) =>
    <String, dynamic>{
      'page': instance.page,
      'limit': instance.limit,
      'total': instance.total,
      'totalPages': instance.totalPages,
      'hasNext': instance.hasNext,
      'hasPrev': instance.hasPrev,
    };

SwaAnalytics _$SwaAnalyticsFromJson(Map<String, dynamic> json) => SwaAnalytics(
      totalProperties: (json['totalProperties'] as num).toInt(),
      totalViews: (json['totalViews'] as num).toInt(),
      totalInquiries: (json['totalInquiries'] as num).toInt(),
      conversionRate: (json['conversionRate'] as num).toDouble(),
      topProperties: (json['topProperties'] as List<dynamic>)
          .map((e) => TopProperty.fromJson(e as Map<String, dynamic>))
          .toList(),
      monthlyStats: (json['monthlyStats'] as List<dynamic>)
          .map((e) => MonthlyStats.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SwaAnalyticsToJson(SwaAnalytics instance) =>
    <String, dynamic>{
      'totalProperties': instance.totalProperties,
      'totalViews': instance.totalViews,
      'totalInquiries': instance.totalInquiries,
      'conversionRate': instance.conversionRate,
      'topProperties': instance.topProperties,
      'monthlyStats': instance.monthlyStats,
    };

TopProperty _$TopPropertyFromJson(Map<String, dynamic> json) => TopProperty(
      id: json['id'] as String,
      title: json['title'] as String,
      views: (json['views'] as num).toInt(),
    );

Map<String, dynamic> _$TopPropertyToJson(TopProperty instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'views': instance.views,
    };

MonthlyStats _$MonthlyStatsFromJson(Map<String, dynamic> json) => MonthlyStats(
      month: json['month'] as String,
      properties: (json['properties'] as num).toInt(),
      views: (json['views'] as num).toInt(),
      inquiries: (json['inquiries'] as num).toInt(),
    );

Map<String, dynamic> _$MonthlyStatsToJson(MonthlyStats instance) =>
    <String, dynamic>{
      'month': instance.month,
      'properties': instance.properties,
      'views': instance.views,
      'inquiries': instance.inquiries,
    };
