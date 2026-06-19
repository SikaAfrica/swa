import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/swa_theme.dart';
import '../widgets/delivery_card.dart';
import '../widgets/delivery_form.dart';
import '../../data/models/swa_delivery_model.dart';

/// Page principale des livraisons MOTO pour SWA
class SwaDeliveryPage extends ConsumerStatefulWidget {
  const SwaDeliveryPage({super.key});

  @override
  ConsumerState<SwaDeliveryPage> createState() => _SwaDeliveryPageState();
}

class _SwaDeliveryPageState extends ConsumerState<SwaDeliveryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  List<SwaDelivery> _activeDeliveries = [];
  List<SwaDelivery> _deliveryHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadDeliveries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDeliveries() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Charger les livraisons depuis le repository
      // final deliveryRepository = ref.read(deliveryRepositoryProvider);
      // _activeDeliveries = await deliveryRepository.getActiveDeliveries();
      // _deliveryHistory = await deliveryRepository.getDeliveryHistory();
      
      // Données simulées pour le moment
      _activeDeliveries = [
        SwaDelivery(
          id: 'delivery_1',
          userId: 'user_123',
          propertyId: 'prop_1',
          propertyTitle: 'Appartement Cocody',
          agentId: 'agent_1',
          agentName: 'Agent Koffi',
          pickupAddress: 'Abidjan, Plateau',
          deliveryAddress: 'Abidjan, Cocody',
          deliveryType: 'documents',
          status: 'in_transit',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          confirmedAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)).toIso8601String(),
          pickedUpAt: DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
          estimatedCost: 1500.0,
          currency: 'XOF',
          priority: 'normal',
        ),
      ];
      
      _deliveryHistory = [
        SwaDelivery(
          id: 'delivery_2',
          userId: 'user_123',
          propertyId: 'prop_2',
          propertyTitle: 'Villa Yopougon',
          agentId: 'agent_2',
          agentName: 'Agent Kouame',
          pickupAddress: 'Abidjan, Zone 4',
          deliveryAddress: 'Abidjan, Yopougon',
          deliveryType: 'keys',
          status: 'delivered',
          createdAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          confirmedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
          pickedUpAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)).toIso8601String(),
          deliveredAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          finalCost: 2000.0,
          currency: 'XOF',
          priority: 'normal',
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
        title: const Text('Livraisons MOTO'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Actives'),
            Tab(text: 'Historique'),
          ],
          indicatorColor: SwaTheme.primaryColor,
          labelColor: SwaTheme.primaryColor,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveDeliveries(),
          _buildDeliveryHistory(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDeliveryDialog,
        backgroundColor: SwaTheme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveDeliveries() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_activeDeliveries.isEmpty) {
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
              'Aucune livraison active',
              style: TextStyle(
                color: SwaTheme.textSecondaryColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez votre première livraison',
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
      onRefresh: _loadDeliveries,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _activeDeliveries.length,
        itemBuilder: (context, index) {
          final delivery = _activeDeliveries[index];
          return DeliveryCard(
            delivery: delivery,
            onTap: () => _showDeliveryDetails(delivery),
            onTrack: () => _trackDelivery(delivery),
            onCancel: delivery.canCancel ? () => _cancelDelivery(delivery) : null,
          );
        },
      ),
    );
  }

  Widget _buildDeliveryHistory() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_deliveryHistory.isEmpty) {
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
              'Aucun historique de livraison',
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
      itemCount: _deliveryHistory.length,
      itemBuilder: (context, index) {
        final delivery = _deliveryHistory[index];
        return DeliveryCard(
          delivery: delivery,
          onTap: () => _showDeliveryDetails(delivery),
          onTrack: null, // Les livraisons terminées ne peuvent pas être suivies
          onCancel: null, // Les livraisons terminées ne peuvent pas être annulées
        );
      },
    );
  }

  void _showCreateDeliveryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SwaTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DeliveryForm(
        onSubmit: _createDelivery,
      ),
    );
  }

  Future<void> _createDelivery({
    required String pickupAddress,
    required String deliveryAddress,
    required String deliveryType,
    String? deliveryInstructions,
  }) async {
    try {
      // TODO: Créer la livraison via le repository
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Création de la livraison en cours...'),
          backgroundColor: SwaTheme.primaryColor,
        ),
      );

      // Simuler la création
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Livraison créée avec succès !'),
            backgroundColor: SwaTheme.successColor,
          ),
        );
        _loadDeliveries();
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

  void _showDeliveryDetails(SwaDelivery delivery) {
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
                  'Détails de la livraison',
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
            
            // Informations de livraison
            _buildDetailRow('ID', delivery.id),
            _buildDetailRow('Statut', delivery.displayStatus),
            _buildDetailRow('Type', delivery.displayDeliveryType),
            _buildDetailRow('Priorité', delivery.displayPriority),
            _buildDetailRow('Coût', delivery.displayCost),
            _buildDetailRow('Propriété', delivery.propertyTitle),
            _buildDetailRow('Agent', delivery.agentName),
            _buildDetailRow('Adresse de retrait', delivery.pickupAddress),
            _buildDetailRow('Adresse de livraison', delivery.deliveryAddress),
            if (delivery.deliveryInstructions != null)
              _buildDetailRow('Instructions', delivery.deliveryInstructions!),
            
            const SizedBox(height: 16),
            
            // Actions
            if (delivery.canTrack)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _trackDelivery(delivery),
                  icon: const Icon(Icons.gps_fixed),
                  label: const Text('Suivre la livraison'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            
            if (delivery.canCancel) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _cancelDelivery(delivery),
                  icon: const Icon(Icons.cancel),
                  label: const Text('Annuler la livraison'),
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
            width: 100,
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

  Future<void> _trackDelivery(SwaDelivery delivery) async {
    try {
      // TODO: Implémenter le suivi de livraison
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Suivi de la livraison en cours...'),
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

  Future<void> _cancelDelivery(SwaDelivery delivery) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Annuler la livraison'),
          content: const Text('Êtes-vous sûr de vouloir annuler cette livraison ?'),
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
        // TODO: Annuler la livraison via le repository
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Annulation de la livraison en cours...'),
            backgroundColor: SwaTheme.primaryColor,
          ),
        );

        // Simuler l'annulation
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Livraison annulée avec succès !'),
              backgroundColor: SwaTheme.successColor,
            ),
          );
          _loadDeliveries();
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
