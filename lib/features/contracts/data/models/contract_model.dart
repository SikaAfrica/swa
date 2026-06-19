// Modèle Contrat SWA
import 'package:flutter/foundation.dart';

enum ContractStatus { draft, pending, active, completed, cancelled }
enum ContractType { sale, rent }

extension ContractStatusX on ContractStatus {
  String get label => switch (this) {
    ContractStatus.draft => 'Brouillon',
    ContractStatus.pending => 'En attente',
    ContractStatus.active => 'Actif',
    ContractStatus.completed => 'Terminé',
    ContractStatus.cancelled => 'Annulé',
  };

  String get color => switch (this) {
    ContractStatus.draft => 'grey',
    ContractStatus.pending => 'orange',
    ContractStatus.active => 'green',
    ContractStatus.completed => 'blue',
    ContractStatus.cancelled => 'red',
  };
}

extension ContractTypeX on ContractType {
  String get label => switch (this) {
    ContractType.sale => 'Vente',
    ContractType.rent => 'Location',
  };

  IconData get icon => switch (this) {
    ContractType.sale => Icons.home,
    ContractType.rent => Icons.key,
  };
}

class Contract {
  final String id;
  final String propertyId;
  final String clientId;
  final String agentId;
  final ContractType type;
  final double amount;
  final String currency;
  final int? durationMonths;
  final DateTime startDate;
  final DateTime? endDate;
  final ContractStatus status;
  final String terms;
  final double? depositAmount;
  final double? monthlyRent;
  final String? notes;
  final String? documentUrl;
  final DateTime? signedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Propriétés enrichies (nom du bien, client)
  final String? propertyTitle;
  final String? clientName;

  const Contract({
    required this.id,
    required this.propertyId,
    required this.clientId,
    required this.agentId,
    required this.type,
    required this.amount,
    required this.currency,
    this.durationMonths,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.terms,
    this.depositAmount,
    this.monthlyRent,
    this.notes,
    this.documentUrl,
    this.signedAt,
    required this.createdAt,
    required this.updatedAt,
    this.propertyTitle,
    this.clientName,
  });

  factory Contract.fromJson(Map<String, dynamic> json) {
    return Contract(
      id: json['id'] as String? ?? '',
      propertyId: json['property_id'] as String? ?? '',
      clientId: json['client_id'] as String? ?? '',
      agentId: json['agent_id'] as String? ?? '',
      type: _parseType(json['contract_type'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'XOF',
      durationMonths: (json['duration_months'] as num?)?.toInt(),
      startDate: _parseDate(json['start_date']) ?? DateTime.now(),
      endDate: _parseDate(json['end_date']),
      status: _parseStatus(json['status'] as String?),
      terms: json['terms'] as String? ?? '',
      depositAmount: (json['deposit_amount'] as num?)?.toDouble(),
      monthlyRent: (json['monthly_rent'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      documentUrl: json['document_url'] as String?,
      signedAt: _parseDate(json['signed_at']),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDate(json['updated_at']) ?? DateTime.now(),
      propertyTitle: json['property_title'] as String?,
      clientName: json['client_name'] as String?,
    );
  }

  static ContractType _parseType(String? value) => switch (value?.toLowerCase()) {
    'rent' || 'location' => ContractType.rent,
    _ => ContractType.sale,
  };

  static ContractStatus _parseStatus(String? value) => switch (value?.toLowerCase()) {
    'draft' => ContractStatus.draft,
    'pending' => ContractStatus.pending,
    'active' => ContractStatus.active,
    'completed' || 'done' => ContractStatus.completed,
    'cancelled' || 'canceled' => ContractStatus.cancelled,
    _ => ContractStatus.draft,
  };

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String get formattedAmount {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(amount % 1000000 == 0 ? 0 : 1)}M $currency';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}k $currency';
    }
    return '$amount $currency';
  }

  String get formattedMonthlyRent {
    if (monthlyRent == null) return '';
    final m = monthlyRent!;
    if (m >= 1000000) return '${(m / 1000000).toStringAsFixed(m % 1000000 == 0 ? 0 : 1)}M';
    if (m >= 1000) return '${(m / 1000).toStringAsFixed(m % 1000 == 0 ? 0 : 1)}k';
    return m.toStringAsFixed(0);
  }

  bool get isSigned => signedAt != null;
  bool get canSign => status == ContractStatus.pending && !isSigned;
  bool get canGenerateDocument => status != ContractStatus.draft;
}

// Aliases pour éviter les conflits d'import
abstract class Icons {
  static const home = IconData(0xe318, fontFamily: 'MaterialIcons');
  static const key = IconData(0xe3ae, fontFamily: 'MaterialIcons');
}

class IconData {
  final int codePoint;
  final String fontFamily;
  const IconData(this.codePoint, {required this.fontFamily});
}
