// Datasource Contrats SWA
import 'package:dio/dio.dart';
import '../models/contract_model.dart';

class ContractsRemoteDatasource {
  final Dio dio;

  ContractsRemoteDatasource({required this.dio});

  /// Liste des contrats de l'utilisateur
  Future<List<Contract>> getContracts({
    bool asAgent = false,
    bool asClient = false,
    ContractStatus? status,
  }) async {
    final queryParams = <String, dynamic>{
      if (asAgent) 'as_agent': 'true',
      if (asClient) 'as_client': 'true',
      if (status != null) 'status': status.name,
    };

    final response = await dio.get(
      '/swa/contracts',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final data = response.data as List<dynamic>;
    return data.map((e) => Contract.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Détail d'un contrat
  Future<Contract> getContract(String contractId) async {
    final response = await dio.get('/swa/contracts/$contractId');
    return Contract.fromJson(response.data as Map<String, dynamic>);
  }

  /// Créer un contrat
  Future<Contract> createContract({
    required String propertyId,
    required String clientId,
    required String agentId,
    required ContractType type,
    required double amount,
    String currency = 'XOF',
    int? durationMonths,
    required DateTime startDate,
    DateTime? endDate,
    required String terms,
    double? depositAmount,
    double? monthlyRent,
  }) async {
    final response = await dio.post('/swa/contracts', data: {
      'property_id': propertyId,
      'client_id': clientId,
      'agent_id': agentId,
      'contract_type': type.name,
      'amount': amount,
      'currency': currency,
      if (durationMonths != null) 'duration_months': durationMonths,
      'start_date': startDate.toIso8601String(),
      if (endDate != null) 'end_date': endDate.toIso8601String(),
      'terms': terms,
      if (depositAmount != null) 'deposit_amount': depositAmount,
      if (monthlyRent != null) 'monthly_rent': monthlyRent,
    });

    return Contract.fromJson(response.data as Map<String, dynamic>);
  }

  /// Mettre à jour un contrat
  Future<Contract> updateContract(
    String contractId, {
    ContractStatus? status,
    String? terms,
    DateTime? endDate,
    String? notes,
  }) async {
    final data = <String, dynamic>{
      if (status != null) 'status': status.name,
      if (terms != null) 'terms': terms,
      if (endDate != null) 'end_date': endDate.toIso8601String(),
      if (notes != null) 'notes': notes,
    };

    final response = await dio.put('/swa/contracts/$contractId', data: data);
    return Contract.fromJson(response.data as Map<String, dynamic>);
  }

  /// Générer le document PDF
  Future<String?> generateDocument(String contractId) async {
    final response = await dio.post('/swa/contracts/$contractId/generate-document');
    return (response.data as Map<String, dynamic>)['document_url'] as String?;
  }

  /// Supprimer un contrat
  Future<void> deleteContract(String contractId) async {
    await dio.delete('/swa/contracts/$contractId');
  }
}
