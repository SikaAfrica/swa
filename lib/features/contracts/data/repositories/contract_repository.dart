// Repository Contrats SWA
import 'package:dio/dio.dart';
import '../../../../core/offline/swa_offline_service.dart';
import '../../../../core/offline/swa_local_datasource.dart';
import '../datasources/contracts_remote_datasource.dart';
import '../models/contract_model.dart';

class ContractRepository {
  final ContractsRemoteDatasource remoteDatasource;
  final SwaLocalDatasource? localDatasource;
  final SwaOfflineService offlineService;

  ContractRepository(
    this.remoteDatasource, {
    SwaLocalDatasource? localDatasource,
  }) : localDatasource = localDatasource,
       offlineService = SwaOfflineService();

  Future<List<Contract>> getContracts({
    bool asAgent = false,
    bool asClient = false,
    ContractStatus? status,
  }) async {
    // Essayer le cache offline si hors ligne
    if (localDatasource != null && !offlineService.isOnline) {
      try {
        final cached = await localDatasource!.getCachedContracts();
        if (cached.isNotEmpty) {
          return cached.map((data) => Contract.fromJson(data)).toList();
        }
      } catch (_) {}
    }

    // Charger depuis l'API
    try {
      final contracts = await remoteDatasource.getContracts(
        asAgent: asAgent,
        asClient: asClient,
        status: status,
      );

      // Sauvegarder dans le cache offline
      await localDatasource?.saveContracts(
        contracts.map((c) => c.toJson()).toList()
      );

      return contracts;
    } on DioException catch (e) {
      // Fallback vers le cache en cas d'erreur réseau
      if (localDatasource != null &&
          (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout)) {
        try {
          final cached = await localDatasource!.getCachedContracts();
          if (cached.isNotEmpty) {
            return cached.map((data) => Contract.fromJson(data)).toList();
          }
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<Contract> getContract(String contractId) async {
    return remoteDatasource.getContract(contractId);
  }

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
    return remoteDatasource.createContract(
      propertyId: propertyId,
      clientId: clientId,
      agentId: agentId,
      type: type,
      amount: amount,
      currency: currency,
      durationMonths: durationMonths,
      startDate: startDate,
      endDate: endDate,
      terms: terms,
      depositAmount: depositAmount,
      monthlyRent: monthlyRent,
    );
  }

  Future<Contract> updateContract(
    String contractId, {
    ContractStatus? status,
    String? terms,
    DateTime? endDate,
    String? notes,
  }) async {
    return remoteDatasource.updateContract(
      contractId,
      status: status,
      terms: terms,
      endDate: endDate,
      notes: notes,
    );
  }

  Future<String?> generateDocument(String contractId) async {
    return remoteDatasource.generateDocument(contractId);
  }

  Future<void> deleteContract(String contractId) async {
    return remoteDatasource.deleteContract(contractId);
  }
}
