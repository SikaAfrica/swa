// Page Contrats SWA — Liste et gestion des contrats
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/ui/subscription_gate.dart';
import '../../data/models/contract_model.dart';
import '../../providers/contracts_provider.dart';

class ContractsPage extends ConsumerStatefulWidget {
  const ContractsPage({super.key});

  @override
  ConsumerState<ContractsPage> createState() => _ContractsPageState();
}

class _ContractsPageState extends ConsumerState<ContractsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SubscriptionGate(
      required: SubscriptionLevel.any,
      featureName: 'Contrats',
      child: Scaffold(
        backgroundColor: SwaTheme.background,
        appBar: AppBar(
          title: const Text('Mes contrats', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: SwaTheme.surface,
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            labelColor: SwaTheme.primary,
            unselectedLabelColor: SwaTheme.textSecondary,
            indicatorColor: SwaTheme.primary,
            tabs: const [
              Tab(text: 'En tant qu\'agent'),
              Tab(text: 'En tant que client'),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list),
              onSelected: (value) => setState(() => _filterStatus = value),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'all', child: Text('Tous')),
                const PopupMenuItem(value: 'active', child: Text('Actifs')),
                const PopupMenuItem(value: 'pending', child: Text('En attente')),
                const PopupMenuItem(value: 'completed', child: Text('Terminés')),
              ],
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _ContractsList(
              provider: myContractsAsAgentProvider,
              filterStatus: _filterStatus,
              emptyMessage: 'Aucun contrat en tant qu\'agent',
            ),
            _ContractsList(
              provider: myContractsAsClientProvider,
              filterStatus: _filterStatus,
              emptyMessage: 'Aucun contrat en tant que client',
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showCreateContract(context),
          icon: const Icon(Icons.add),
          label: const Text('Nouveau'),
          backgroundColor: SwaTheme.primary,
        ),
      ),
    );
  }

  void _showCreateContract(BuildContext context) {
    // TODO: Navigate to create contract page or show bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Création de contrat — à implémenter')),
    );
  }
}

class _ContractsList extends ConsumerWidget {
  final FutureProvider<List<Contract>> provider;
  final String filterStatus;
  final String emptyMessage;

  const _ContractsList({
    required this.provider,
    required this.filterStatus,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contractsAsync = ref.watch(provider);

    return contractsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: SwaTheme.error),
            const SizedBox(height: 12),
            Text('Erreur de chargement', style: TextStyle(color: SwaTheme.textSecondary)),
            TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
      data: (contracts) {
        // Filter
        var filtered = contracts;
        if (filterStatus != 'all') {
          filtered = contracts.where((c) => c.status.name == filterStatus).toList();
        }

        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.description_outlined, size: 56, color: SwaTheme.textTertiary),
                const SizedBox(height: 16),
                Text(
                  emptyMessage,
                  style: TextStyle(color: SwaTheme.textSecondary, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(provider),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _ContractCard(contract: filtered[index]),
          ),
        );
      },
    );
  }
}

class _ContractCard extends ConsumerWidget {
  final Contract contract;

  const _ContractCard({required this.contract});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = _getStatusColor(contract.status);

    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwaTheme.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _showContractDetail(context, contract),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        contract.status.label,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(contract.type.icon, size: 18, color: SwaTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      contract.type.label,
                      style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  contract.propertyTitle ?? 'Bien #${contract.propertyId.substring(0, 8)}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Client: ${contract.clientName ?? contract.clientId.substring(0, 8)}',
                  style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      contract.formattedAmount,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.primary),
                    ),
                    if (contract.monthlyRent != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: SwaTheme.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${contract.formattedMonthlyRent}/mois',
                          style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: SwaTheme.textTertiary),
                    const SizedBox(width: 6),
                    Text(
                      '${_fmtDate(contract.startDate)} - ${_fmtDate(contract.endDate)}',
                      style: TextStyle(fontSize: 12, color: SwaTheme.textTertiary),
                    ),
                  ],
                ),
                if (contract.canGenerateDocument) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (contract.documentUrl == null)
                        TextButton.icon(
                          onPressed: () => _generateDocument(context, ref, contract.id),
                          icon: const Icon(Icons.description_outlined, size: 16),
                          label: const Text('Générer doc'),
                          style: TextButton.styleFrom(
                            foregroundColor: SwaTheme.primary,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                          ),
                        )
                      else
                        TextButton.icon(
                          onPressed: () => _openDocument(contract.documentUrl!),
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: const Text('Voir doc'),
                          style: TextButton.styleFrom(
                            foregroundColor: SwaTheme.success,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                          ),
                        ),
                      const Spacer(),
                      if (contract.canSign)
                        ElevatedButton.icon(
                          onPressed: () => _signContract(context, ref, contract.id),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Signer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SwaTheme.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 32),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(ContractStatus status) => switch (status) {
    ContractStatus.active => SwaTheme.success,
    ContractStatus.pending => Colors.orange,
    ContractStatus.completed => SwaTheme.primary,
    ContractStatus.cancelled => SwaTheme.error,
    ContractStatus.draft => Colors.grey,
  };

  String _fmtDate(DateTime? date) {
    if (date == null) return '...';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showContractDetail(BuildContext context, Contract contract) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContractDetailSheet(contract: contract),
    );
  }

  Future<void> _generateDocument(BuildContext context, WidgetRef ref, String contractId) async {
    try {
      final notifier = ref.read(contractsNotifierProvider.notifier);
      await notifier.generateDocument(contractId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Document généré'), backgroundColor: SwaTheme.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  void _openDocument(String url) {
    // TODO: Launch URL
  }

  Future<void> _signContract(BuildContext context, WidgetRef ref, String contractId) async {
    // TODO: Implement signature flow
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signature — à implémenter')),
    );
  }
}

class _ContractDetailSheet extends StatelessWidget {
  final Contract contract;

  const _ContractDetailSheet({required this.contract});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Détail du contrat', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          _detailRow('Type', contract.type.label),
          _detailRow('Statut', contract.status.label),
          _detailRow('Montant', contract.formattedAmount),
          if (contract.monthlyRent != null) _detailRow('Loyer mensuel', '${contract.formattedMonthlyRent} ${contract.currency}'),
          _detailRow('Date début', _fmtDate(contract.startDate)),
          if (contract.endDate != null) _detailRow('Date fin', _fmtDate(contract.endDate)),
          if (contract.depositAmount != null) _detailRow('Caution', '${contract.depositAmount} ${contract.currency}'),
          const SizedBox(height: 16),
          Text('Conditions:', style: TextStyle(fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SwaTheme.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(contract.terms, style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _fmtDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
