// Providers Contrats SWA
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/swa_providers.dart';
import '../data/datasources/contracts_remote_datasource.dart';
import '../data/models/contract_model.dart';

/// Datasource provider
final contractsDatasourceProvider = Provider<ContractsRemoteDatasource>((ref) {
  final dio = ref.watch(dioProvider);
  return ContractsRemoteDatasource(dio: dio);
});

/// Provider pour la liste des contrats (comme agent)
final myContractsAsAgentProvider = FutureProvider<List<Contract>>((ref) async {
  final ds = ref.watch(contractsDatasourceProvider);
  return ds.getContracts(asAgent: true);
});

/// Provider pour la liste des contrats (comme client)
final myContractsAsClientProvider = FutureProvider<List<Contract>>((ref) async {
  final ds = ref.watch(contractsDatasourceProvider);
  return ds.getContracts(asClient: true);
});

/// Provider pour tous les contrats de l'utilisateur
final myAllContractsProvider = FutureProvider<List<Contract>>((ref) async {
  final ds = ref.watch(contractsDatasourceProvider);
  // On récupère les deux et on merge
  final asAgent = await ds.getContracts(asAgent: true);
  final asClient = await ds.getContracts(asClient: true);
  
  // Merge sans doublons (par ID)
  final all = <String, Contract>{};
  for (final c in [...asAgent, ...asClient]) {
    all[c.id] = c;
  }
  return all.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});

/// Provider famille pour un contrat spécifique
final contractDetailProvider = FutureProvider.family<Contract, String>((ref, contractId) async {
  final ds = ref.watch(contractsDatasourceProvider);
  return ds.getContract(contractId);
});

/// Notifier pour les actions sur contrats
class ContractsNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  
  ContractsNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> createContract({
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
    state = const AsyncValue.loading();
    try {
      final ds = _ref.read(contractsDatasourceProvider);
      await ds.createContract(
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
      // Invalidate providers
      _ref.invalidate(myAllContractsProvider);
      _ref.invalidate(myContractsAsAgentProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateStatus(String contractId, ContractStatus status) async {
    try {
      final ds = _ref.read(contractsDatasourceProvider);
      await ds.updateContract(contractId, status: status);
      _ref.invalidate(contractDetailProvider(contractId));
      _ref.invalidate(myAllContractsProvider);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> generateDocument(String contractId) async {
    try {
      final ds = _ref.read(contractsDatasourceProvider);
      final url = await ds.generateDocument(contractId);
      _ref.invalidate(contractDetailProvider(contractId));
      return url;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteContract(String contractId) async {
    try {
      final ds = _ref.read(contractsDatasourceProvider);
      await ds.deleteContract(contractId);
      _ref.invalidate(myAllContractsProvider);
      _ref.invalidate(myContractsAsAgentProvider);
    } catch (e) {
      rethrow;
    }
  }
}

final contractsNotifierProvider = StateNotifierProvider<ContractsNotifier, AsyncValue<void>>((ref) {
  return ContractsNotifier(ref);
});
