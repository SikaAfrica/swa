import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/swa_theme.dart';
import '../widgets/cargo_transport_card.dart';
import '../widgets/cargo_transport_form.dart';
import '../../data/models/swa_cargo_model.dart';
import '../providers/swa_cargo_provider.dart';
import '../../../communication/data/models/swa_conversation_model.dart';
import '../../../communication/presentation/pages/swa_chat_page.dart';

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
    _tabController = TabController(length: 3, vsync: this);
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
        title: const Text('LOTO Cargo'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Activités'),
            Tab(text: 'Services'),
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
          _buildServicesTab(),
          _buildTransportHistory(),
        ],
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
                onChat: transport.driverInfo != null ? () => _openDriverChat(transport) : null,
                onCall: transport.driverInfo != null ? () => _callDriver(transport) : null,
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

  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Que souhaitez-vous faire ?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: SwaTheme.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choisissez un service pour commencer',
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 20),

          // Carte Marchandise
          _buildServiceCard(
            icon: Icons.local_shipping,
            title: 'Envoyer une marchandise',
            subtitle: 'Meubles, matériaux, équipements, colis...',
            color: SwaTheme.primaryColor,
            onTap: () => _showCreateTransportDialog(initialTab: 0),
          ),
          const SizedBox(height: 16),

          // Carte Déménagement
          _buildServiceCard(
            icon: Icons.moving,
            title: 'Planifier un déménagement',
            subtitle: 'Transportez toutes vos affaires d\'un logement à un autre',
            color: Colors.orange,
            onTap: () => _showCreateTransportDialog(initialTab: 1),
          ),
          const SizedBox(height: 24),

          // Étapes
          Text(
            'Comment ça marche ?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildStep('1', 'Choisissez votre service', 'Marchandise ou déménagement'),
          _buildStep('2', 'Remplissez le formulaire', 'Adresses, type, poids, volume'),
          _buildStep('3', 'Recevez un devis', 'Prix estimé selon la distance'),
          _buildStep('4', 'Suivez en temps réel', 'Tracking de votre transport'),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: SwaTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String number, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: SwaTheme.primaryColor,
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: SwaTheme.textColor)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: SwaTheme.textSecondaryColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateTransportDialog({int initialTab = 0}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SwaTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => CargoTransportForm(
        onSubmit: _createTransport,
        initialTab: initialTab,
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

      final createParams = {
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
            
            // Boutons Chat / Appeler
            if (transport.driverInfo != null) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _openDriverChat(transport);
                      },
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Discuter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SwaTheme.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _callDriver(transport);
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('Appeler'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF66BB6A),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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

  void _openDriverChat(SwaCargoTransport transport) {
    final driver = transport.driverInfo;
    if (driver == null) return;

    final conversation = SwaConversation(
      id: 'loto_cargo_${transport.id}',
      participantId: driver.id,
      participantName: driver.name,
      lastMessage: '',
      createdAt: transport.createdAt,
      type: 'loto_cargo',
      context: {
        'transport_id': transport.id,
        'cargo_type': transport.cargoType,
        'pickup_address': transport.pickupAddress,
        'delivery_address': transport.deliveryAddress,
        'driver_id': driver.id,
        'driver_name': driver.name,
        'driver_phone': driver.phone,
      },
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SwaChatPage(conversation: conversation),
      ),
    );
  }

  Future<void> _callDriver(SwaCargoTransport transport) async {
    final driver = transport.driverInfo;
    if (driver == null) return;

    final uri = Uri.parse('tel:${driver.phone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Impossible d\'appeler ${driver.phone}'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    }
  }
}
