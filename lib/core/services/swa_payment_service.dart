// Service de Paiement SWA — Wave + Orange + MTN (Sandbox ready)
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

enum PaymentMethod { wave, orange, mtn }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.wave => 'Wave',
    PaymentMethod.orange => 'Orange Money',
    PaymentMethod.mtn => 'MTN MoMo',
  };

  String get icon => switch (this) {
    PaymentMethod.wave => 'wave',
    PaymentMethod.orange => 'orange',
    PaymentMethod.mtn => 'mtn',
  };
}

class PaymentResponse {
  final String paymentId;
  final String status;
  final String? checkoutUrl;
  final String? transactionId;
  final String message;
  final bool testMode;

  PaymentResponse({
    required this.paymentId,
    required this.status,
    this.checkoutUrl,
    this.transactionId,
    required this.message,
    this.testMode = true,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) => PaymentResponse(
    paymentId: json['payment_id'] as String,
    status: json['status'] as String,
    checkoutUrl: json['checkout_url'] as String?,
    transactionId: json['transaction_id'] as String?,
    message: json['message'] as String,
    testMode: json['test_mode'] as bool? ?? true,
  );
}

class PaymentStatus {
  final String paymentId;
  final String status;
  final String planId;
  final String method;
  final int amount;
  final String currency;
  final DateTime? paidAt;
  final bool testMode;

  PaymentStatus({
    required this.paymentId,
    required this.status,
    required this.planId,
    required this.method,
    required this.amount,
    this.currency = 'XOF',
    this.paidAt,
    this.testMode = true,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) => PaymentStatus(
    paymentId: json['payment_id'] as String,
    status: json['status'] as String,
    planId: json['plan_id'] as String,
    method: json['method'] as String,
    amount: (json['amount'] as num).toInt(),
    currency: json['currency'] as String? ?? 'XOF',
    paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at'] as String) : null,
    testMode: json['test_mode'] as bool? ?? true,
  );
}

class SwaPaymentService {
  final Dio dio;

  SwaPaymentService({required this.dio});

  /// Initier un paiement
  Future<PaymentResponse> initiatePayment({
    required String planId,
    required PaymentMethod method,
    String? phoneNumber,
    String? returnUrl,
  }) async {
    final response = await dio.post('/swa/payments/initiate', data: {
      'plan_id': planId,
      'method': method.name,
      'phone_number': phoneNumber,
      'return_url': returnUrl,
    });

    return PaymentResponse.fromJson(response.data as Map<String, dynamic>);
  }

  /// Confirmer un paiement (sandbox uniquement)
  Future<Map<String, dynamic>> confirmPayment(String paymentId) async {
    final response = await dio.post('/swa/payments/$paymentId/confirm');
    return response.data as Map<String, dynamic>;
  }

  /// Simuler un échec (sandbox uniquement)
  Future<Map<String, dynamic>> failPayment(String paymentId, {String reason = ''}) async {
    final response = await dio.post('/swa/payments/$paymentId/fail', queryParameters: {
      'reason': reason,
    });
    return response.data as Map<String, dynamic>;
  }

  /// Vérifier le statut d'un paiement
  Future<PaymentStatus> getPaymentStatus(String paymentId) async {
    final response = await dio.get('/swa/payments/$paymentId/status');
    return PaymentStatus.fromJson(response.data as Map<String, dynamic>);
  }

  /// Liste des méthodes disponibles
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await dio.get('/swa/payments/methods');
    return (response.data['methods'] as List).cast<Map<String, dynamic>>();
  }
}
