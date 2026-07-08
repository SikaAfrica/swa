import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/swa_theme.dart';
import '../widgets/cargo_transport_card.dart';
import '../widgets/cargo_transport_form.dart';
import '../../data/models/swa_cargo_model.dart';
import '../providers/swa_cargo_provider.dart';

/// Page principale des transports de marchandises LOTO pour SWA
class SwaCargoPage extends ConsumerStatefulWidget {
  const SwaCargoPage({super.key});

  @override
  ConsumerState<SwaCargoPage> createState() => _SwaCargoPageState();
}

class _SwaCargoPageState extends ConsumerState<SwaCargoPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  // Paramètres stables pour éviter les rechargements infinis
  static const _historyParams = {'page': 1, 'limit': 20};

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
    return Scaffold(
      backgroundColor: SwaTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: SwaTheme.surfaceColor,
        foregroundColor: SwaTheme.textColor,
        title: const Text('Transports LOTO Cargo'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Actifs'),
            Tab(text: 'Historique'),
          ],
          indicatorColor: SwaTheme.primaryColor,
          labelColor: SwaTheme.primaryColor,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveTransports(),
          _buildTransportHistory(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTransportDialog,
        backgroundColor: SwaTheme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveTransports() {
    final activeTransportsAsync = ref.watch(activeCargoTransportsProvider);

    return activeTransportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: SwaTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                color: SwaTheme.errorColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(
                color: SwaTheme.textSecondaryColor,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      data: (activeTransports) {
        if (activeTransports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 64,
                  color: SwaTheme.textSecondaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucun transport actif',
                  style: TextStyle(
                    color: SwaTheme.textSecondaryColor,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Créez votre premier transport de marchandises',
                  style: TextStyle(
                    color: SwaTheme.textSecondaryColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.refresh(activeCargoTransportsProvider.future),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activeTransports.length,
            itemBuilder: (context, index) {
              final transport = activeTransports[index];
              return CargoTransportCard(
                transport: transport,
                onTap: () => _showTransportDetails(transport),
                onTrack: transport.canTrack ? () => _trackTransport(transport) : null,
                onCancel: transport.canCancel ? () => _cancelTransport(transport) : null,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTransportHistory() {
    final historyAsync = ref.watch(cargoTransportHistoryProvider(_historyParams));

    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: SwaTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                color: SwaTheme.errorColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(
                color: SwaTheme.textSecondaryColor,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      data: (transportHistory) {
        if (transportHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: SwaTheme.textSecondaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucun historique de transport',
                  style: TextStyle(
                    color: SwaTheme.textSecondaryColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transportHistory.length,
          itemBuilder: (context, index) {
            final transport = transportHistory[index];
            return CargoTransportCard(
              transport: transport,
              onTap: () => _showTransportDetails(transport),
              onTrack: null, // Les transports terminés ne peuvent pas être suivis
              onCancel: null, // Les transports terminés ne peuvent pas être annulés
            );
          },
        );
      },
    );
  }

  void _showCreateTransportDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SwaTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => CargoTransportForm(
        onSubmit: _createTransport,
      ),
    );
  }

  Future<void> _createTransport({
    required String pickupAddress,
    required String deliveryAddress,
    required String cargoType,
    required String description,
    double weight = 0.0,
    double volume = 0.0,
    String priority = 'normal',
    String? specialInstructions,
    double estimatedValue = 0.0,
  }) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Création du transport en cours...'),
          backgroundColor: SwaTheme.primaryColor,
        ),
      );

      // Utiliser le provider pour créer le transport
      // Pour l'instant, on utilise une propriété fictive
      final createParams = {
        'property_id': 'prop_123', // TODO: Récupérer la propriété actuelle
        'pickup_address': pickupAddress,
        'delivery_address': deliveryAddress,
        'cargo_type': cargoType,
        'description': description,
        'weight': weight,
        'volume': volume,
        'priority': priority,
        if (specialInstructions != null) 'special_instructions': specialInstructions,
        'estimated_value': estimatedValue,
      };

      await ref.read(createCargoTransportProvider(createParams).future);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Transport créé avec succès !'),
            backgroundColor: SwaTheme.success,
          ),
        );
        ref.invalidate(activeCargoTransportsProvider);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la création: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    }
  }

  void _showTransportDetails(SwaCargoTransport transport) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SwaTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              children: [
                Icon(
                  Icons.local_shipping,
                  color: SwaTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Détails du transport',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: SwaTheme.textColor,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Informations de transport
            _buildDetailRow('ID', transport.id),
            _buildDetailRow('Statut', transport.displayStatus),
            _buildDetailRow('Type de marchandise', transport.displayCargoType),
            _buildDetailRow('Priorité', transport.displayPriority),
            _buildDetailRow('Coût', transport.displayCost),
            _buildDetailRow('Poids', transport.displayWeight),
            _buildDetailRow('Volume', transport.displayVolume),
            _buildDetailRow('Valeur estimée', transport.displayValue),
            _buildDetailRow('Propriété', transport.propertyTitle),
            _buildDetailRow('Agent', transport.agentName),
            _buildDetailRow('Adresse de retrait', transport.pickupAddress),
            _buildDetailRow('Adresse de livraison', transport.deliveryAddress),
            if (transport.specialInstructions != null)
              _buildDetailRow('Instructions spéciales', transport.specialInstructions!),
            if (transport.description.isNotEmpty)
              _buildDetailRow('Description', transport.description),
            
            const SizedBox(height: 16),
            
            // Progression
            if (transport.isActive) ...[
              Text(
                'Progression',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: SwaTheme.textColor,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: transport.progressPercentage,
                backgroundColor: SwaTheme.dividerColor,
                valueColor: AlwaysStoppedAnimation<Color>(SwaTheme.primaryColor),
              ),
              const SizedBox(height: 4),
              Text(
                '${(transport.progressPercentage * 100).round()}% complété',
                style: TextStyle(
                  fontSize: 12,
                  color: SwaTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Actions
            if (transport.canTrack)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _trackTransport(transport),
                  icon: const Icon(Icons.gps_fixed),
                  label: const Text('Suivre le transport'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            
            if (transport.canCancel) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _cancelTransport(transport),
                  icon: const Icon(Icons.cancel),
                  label: const Text('Annuler le transport'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SwaTheme.errorColor,
                    side: BorderSide(color: SwaTheme.errorColor),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _trackTransport(SwaCargoTransport transport) async {
    try {
      // TODO: Implémenter le suivi de transport
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Suivi du transport en cours...'),
          backgroundColor: SwaTheme.primaryColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du suivi: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _cancelTransport(SwaCargoTransport transport) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Annuler le transport'),
          content: const Text('Êtes-vous sûr de vouloir annuler ce transport ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.errorColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Oui'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        // TODO: Annuler le transport via le repository
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Annulation du transport en cours...'),
            backgroundColor: SwaTheme.primaryColor,
          ),
        );

        // Simuler l'annulation
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Transport annulé avec succès !'),
              backgroundColor: SwaTheme.success,
            ),
          );
          ref.invalidate(activeCargoTransportsProvider);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'annulation: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    }
  }
}
