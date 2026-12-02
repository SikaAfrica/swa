// Modèles Sika Emoney pour SWA
class SikaEmoneySubscriptionPlan {
  final String id;
  final String planId;
  final String spaceType;
  final String name;
  final String tier;
  final double priceMonthly;
  final double priceYearly;
  final int trialMonths;
  final double trialPrice;
  final List<String> features;
  final Map<String, dynamic> limits;
  final double commissionRate;
  final bool prioritySupport;
  final bool analyticsAccess;
  final String? description;

  const SikaEmoneySubscriptionPlan({
    required this.id,
    required this.planId,
    required this.spaceType,
    required this.name,
    required this.tier,
    required this.priceMonthly,
    required this.priceYearly,
    required this.trialMonths,
    required this.trialPrice,
    required this.features,
    required this.limits,
    required this.commissionRate,
    required this.prioritySupport,
    required this.analyticsAccess,
    this.description,
  });

  factory SikaEmoneySubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SikaEmoneySubscriptionPlan(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      planId: json['plan_id'] as String? ?? '',
      spaceType: json['space_type'] as String? ?? '',
      name: json['name'] as String? ?? '',
      tier: json['tier'] as String? ?? '',
      priceMonthly: (json['price_monthly'] as num?)?.toDouble() ?? 0.0,
      priceYearly: (json['price_yearly'] as num?)?.toDouble() ?? 0.0,
      trialMonths: json['trial_months'] as int? ?? 0,
      trialPrice: (json['trial_price'] as num?)?.toDouble() ?? 0.0,
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      limits: json['limits'] as Map<String, dynamic>? ?? {},
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0.0,
      prioritySupport: json['priority_support'] as bool? ?? false,
      analyticsAccess: json['analytics_access'] as bool? ?? false,
      description: json['description'] as String?,
    );
  }
}

class SikaEmoneySubscription {
  final String id;
  final String userId;
  final String spaceId;
  final String spaceType;
  final String planId;
  final String planName;
  final String tier;
  final String status;
  final double priceMonthly;
  final double priceYearly;
  final String currency;
  final DateTime startDate;
  final DateTime endDate;
  final bool autoRenew;
  final String recurringMode;
  final String? paymentMethod;
  final String? paymentMandateId;
  final int trialMonths;
  final DateTime? trialEndDate;
  final List<String> features;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? cancelledAt;

  const SikaEmoneySubscription({
    required this.id,
    required this.userId,
    required this.spaceId,
    required this.spaceType,
    required this.planId,
    required this.planName,
    required this.tier,
    required this.status,
    required this.priceMonthly,
    required this.priceYearly,
    required this.currency,
    required this.startDate,
    required this.endDate,
    required this.autoRenew,
    required this.recurringMode,
    this.paymentMethod,
    this.paymentMandateId,
    required this.trialMonths,
    this.trialEndDate,
    required this.features,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.cancelledAt,
  });

  factory SikaEmoneySubscription.fromJson(Map<String, dynamic> json) {
    return SikaEmoneySubscription(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      spaceId: json['space_id'] as String? ?? '',
      spaceType: json['space_type'] as String? ?? '',
      planId: json['plan_id'] as String? ?? '',
      planName: json['plan_name'] as String? ?? '',
      tier: json['tier'] as String? ?? '',
      status: json['status'] as String? ?? '',
      priceMonthly: (json['price_monthly'] as num?)?.toDouble() ?? 0.0,
      priceYearly: (json['price_yearly'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'XOF',
      startDate: DateTime.tryParse(json['start_date'] as String? ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['end_date'] as String? ?? '') ?? DateTime.now(),
      autoRenew: json['auto_renew'] as bool? ?? false,
      recurringMode: json['recurring_mode'] as String? ?? 'assisted',
      paymentMethod: json['payment_method'] as String?,
      paymentMandateId: json['payment_mandate_id'] as String?,
      trialMonths: json['trial_months'] as int? ?? 0,
      trialEndDate: json['trial_end_date'] != null ? DateTime.tryParse(json['trial_end_date'] as String) : null,
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
      cancelledAt: json['cancelled_at'] != null ? DateTime.tryParse(json['cancelled_at'] as String) : null,
    );
  }
}
