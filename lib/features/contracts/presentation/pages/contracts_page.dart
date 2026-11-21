import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/widgets/swa_app_bar.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../data/models/contract_model.dart';
import '../../data/datasources/contracts_remote_datasource.dart';
import '../../data/repositories/contract_repository.dart';
import '../widgets/contract_card.dart';
import '../widgets/create_contract_dialog.dart';

final contractsProvider = FutureProvider<List<Contract>>((ref) async {
  final dio = ref.read(dioProvider);
  final repository = ContractRepository(ContractsRemoteDatasource(dio: dio));
  return repository.getContracts();
});

class ContractsPage extends ConsumerStatefulWidget {
  const ContractsPage({super.key});

  @override
  ConsumerState<ContractsPage> createState() => _ContractsPageState();
}

class _ContractsPageState extends ConsumerState<ContractsPage> {
  String _selectedStatus = 'all';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final contractsAsync = ref.watch(contractsProvider);

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Contrats'),
        backgroundColor: SwaTheme.surface,
        foregroundColor: SwaTheme.textPrimary,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateContract(context),
        tooltip: 'Nouveau contrat',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: contractsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _buildError(context, e),
              data: (contracts) => _buildContractsList(context, contracts),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: SwaTheme.surface,
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un contrat...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tous', 'all'),
                _buildFilterChip('Brouillons', 'draft'),
                _buildFilterChip('En attente', 'pending'),
                _buildFilterChip('Actifs', 'active'),
                _buildFilterChip('Terminés', 'completed'),
                _buildFilterChip('Annulés', 'cancelled'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => setState(() => _selectedStatus = value),
        selectedColor: SwaTheme.primary.withOpacity(0.2),
        checkmarkColor: SwaTheme.primary,
      ),
    );
  }

  Widget _buildContractsList(BuildContext context, List<Contract> contracts) {
    var filteredContracts = contracts;

    if (_selectedStatus != 'all') {
      filteredContracts = filteredContracts
          .where((c) => c.status.name == _selectedStatus)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filteredContracts = filteredContracts
          .where((c) =>
              (c.propertyTitle?.toLowerCase().contains(query) ?? false) ||
              (c.clientName?.toLowerCase().contains(query) ?? false) ||
              c.id.toLowerCase().contains(query))
          .toList();
    }

    if (filteredContracts.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(contractsProvider);
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: filteredContracts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return ContractCard(
            contract: filteredContracts[index],
            onTap: () => _showContractDetails(context, filteredContracts[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 64,
            color: SwaTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun contrat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Créez votre premier contrat pour commencer',
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateContract(context),
            icon: const Icon(Icons.add),
            label: const Text('Nouveau contrat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SwaTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, Object e) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: SwaTheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Erreur de chargement',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            e.toString(),
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => ref.refresh(contractsProvider.future),
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  void _showCreateContract(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateContractDialog(),
    ).then((_) {
      ref.invalidate(contractsProvider);
    });
  }

  void _showContractDetails(BuildContext context, Contract contract) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ContractDetailsSheet(contract: contract),
    ).then((_) {
      ref.invalidate(contractsProvider);
    });
  }
}

class _ContractDetailsSheet extends StatelessWidget {
  final Contract contract;

  const _ContractDetailsSheet({required this.contract});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: SwaTheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildInfoSection(),
                    const SizedBox(height: 16),
                    _buildTermsSection(),
                    const SizedBox(height: 16),
                    _buildActionsSection(context),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: SwaTheme.border)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: SwaTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contract.propertyTitle ?? 'Bien immobilier',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contract.clientName ?? 'Client',
                      style: TextStyle(
                        fontSize: 14,
                        color: SwaTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        contract.status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (contract.status) {
      case ContractStatus.draft:
        return Colors.grey;
      case ContractStatus.pending:
        return Colors.orange;
      case ContractStatus.active:
        return Colors.green;
      case ContractStatus.completed:
        return Colors.blue;
      case ContractStatus.cancelled:
        return Colors.red;
    }
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Type', contract.type.label),
          _buildInfoRow('Montant', contract.formattedAmount),
          if (contract.monthlyRent != null)
            _buildInfoRow('Loyer mensuel', contract.formattedMonthlyRent),
          if (contract.depositAmount != null)
            _buildInfoRow('Caution', '${contract.depositAmount} ${contract.currency}'),
          _buildInfoRow('Début', _formatDate(contract.startDate)),
          if (contract.endDate != null)
            _buildInfoRow('Fin', _formatDate(contract.endDate!)),
          if (contract.signedAt != null)
            _buildInfoRow('Signé le', _formatDate(contract.signedAt!)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: SwaTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Conditions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            contract.terms,
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textPrimary,
            ),
          ),
          if (contract.notes != null) ...[
            const SizedBox(height: 12),
            Text(
              'Notes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              contract.notes!,
              style: TextStyle(
                fontSize: 13,
                color: SwaTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (contract.canSign)
          ElevatedButton.icon(
            onPressed: () => _signContract(context),
            icon: const Icon(Icons.edit_document),
            label: const Text('Signer le contrat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SwaTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        if (contract.canGenerateDocument) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _generateDocument(context),
            icon: const Icon(Icons.download),
            label: const Text('Télécharger le document'),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _cancelContract(context),
          icon: const Icon(Icons.cancel),
          label: const Text('Annuler'),
          style: OutlinedButton.styleFrom(
            foregroundColor: SwaTheme.error,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _signContract(BuildContext context) {
    // TODO: Implémenter la signature du contrat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signature du contrat - à implémenter')),
    );
  }

  void _generateDocument(BuildContext context) {
    // TODO: Implémenter la génération du document
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Génération du document - à implémenter')),
    );
  }

  void _cancelContract(BuildContext context) {
    Navigator.pop(context);
  }
}
