import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/swa_theme.dart';
import '../widgets/cargo_transport_card.dart';
import '../widgets/cargo_transport_form.dart';
import '../../data/models/swa_cargo_model.dart';

/// Page principale des transports de marchandises LOTO pour SWA
class SwaCargoPage extends ConsumerStatefulWidget {
  const SwaCargoPage({super.key});

  @override
  ConsumerState<SwaCargoPage> createState() => _SwaCargoPageState();
}

class _SwaCargoPageState extends ConsumerState<SwaCargoPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  List<SwaCargoTransport> _activeTransports = [];
  List<SwaCargoTransport> _transportHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTransports();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTransports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Charger les transports depuis le repository
      // final cargoRepository = ref.read(cargoRepositoryProvider);
      // _activeTransports = await cargoRepository.getActiveCargoTransports();
      // _transportHistory = await cargoRepository.getCargoTransportHistory();
      
      // Données simulées pour le moment
      _activeTransports = [
        SwaCargoTransport(
          id: 'cargo_1',
          userId: 'user_123',
          propertyId: 'prop_1',
          propertyTitle: 'Villa Marcory',
          agentId: 'agent_1',
          agentName: 'Agent Koffi',
          pickupAddress: 'Abidjan, Zone Industrielle',
          deliveryAddress: 'Abidjan, Marcory',
          cargoType: 'furniture',
          description: 'Meubles de salon et chambre',
          weight: 250.0,
          volume: 2.5,
          status: 'in_transit',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
          confirmedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)).toIso8601String(),
          loadingStartedAt: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          inTransitAt: DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          estimatedCost: 15000.0,
          currency: 'XOF',
          priority: 'normal',
          estimatedValue: 250000.0,
        ),
      ];
      
      _transportHistory = [
        SwaCargoTransport(
          id: 'cargo_2',
          userId: 'user_123',
          propertyId: 'prop_2',
          propertyTitle: 'Appartement Plateau',
          agentId: 'agent_2',
          agentName: 'Agent Kouame',
          pickupAddress: 'Abidjan, Magasin Bricolage',
          deliveryAddress: 'Abidjan, Plateau',
          cargoType: 'materials',
          description: 'Matériaux de rénovation',
          weight: 150.0,
          volume: 1.8,
          status: 'completed',
          createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          confirmedAt: DateTime.now().subtract(const Duration(days: 2, hours: 2)).toIso8601String(),
          loadingStartedAt: DateTime.now().subtract(const Duration(days: 2, hours: 1)).toIso8601String(),
          inTransitAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          unloadingStartedAt: DateTime.now().subtract(const Duration(days: 1, hours: 23)).toIso8601String(),
          completedAt: DateTime.now().subtract(const Duration(days: 1, hours: 22)).toIso8601String(),
          finalCost: 12000.0,
          currency: 'XOF',
          priority: 'normal',
          estimatedValue: 80000.0,
        ),
      ];
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_activeTransports.isEmpty) {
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
      onRefresh: _loadTransports,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _activeTransports.length,
        itemBuilder: (context, index) {
          final transport = _activeTransports[index];
          return CargoTransportCard(
            transport: transport,
            onTap: () => _showTransportDetails(transport),
            onTrack: transport.canTrack ? () => _trackTransport(transport) : null,
            onCancel: transport.canCancel ? () => _cancelTransport(transport) : null,
          );
        },
      ),
    );
  }

  Widget _buildTransportHistory() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_transportHistory.isEmpty) {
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
      itemCount: _transportHistory.length,
      itemBuilder: (context, index) {
        final transport = _transportHistory[index];
        return CargoTransportCard(
          transport: transport,
          onTap: () => _showTransportDetails(transport),
          onTrack: null, // Les transports terminés ne peuvent pas être suivis
          onCancel: null, // Les transports terminés ne peuvent pas être annulés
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
      // TODO: Créer le transport via le repository
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Création du transport en cours...'),
          backgroundColor: SwaTheme.primaryColor,
        ),
      );

      // Simuler la création
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transport créé avec succès !'),
            backgroundColor: SwaTheme.successColor,
          ),
        );
        _loadTransports();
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
                    side: const BorderSide(color: SwaTheme.errorColor),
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
        const SnackBar(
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
          const SnackBar(
            content: Text('Annulation du transport en cours...'),
            backgroundColor: SwaTheme.primaryColor,
          ),
        );

        // Simuler l'annulation
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transport annulé avec succès !'),
              backgroundColor: SwaTheme.successColor,
            ),
          );
          _loadTransports();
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
