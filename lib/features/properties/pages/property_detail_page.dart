// Page de détails d'une propriété SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/property_image_gallery.dart';
import '../widgets/property_features_widget.dart';
import '../widgets/contact_agent_widget.dart';
import '../../../features/auth/presentation/widgets/auth_required_bottom_sheet.dart';
import '../../../features/communication/presentation/pages/swa_chat_page.dart';
import '../../../features/communication/data/models/swa_conversation_model.dart';

class PropertyDetailPage extends ConsumerStatefulWidget {
  final String propertyId;
  
  const PropertyDetailPage({
    super.key,
    required this.propertyId,
  });

  @override
  ConsumerState<PropertyDetailPage> createState() => _PropertyDetailPageState();
}

class _PropertyDetailPageState extends ConsumerState<PropertyDetailPage> {
  bool _isFavorite = false;

  Future<void> _contactAgentViaChat(Property property) async {
    if (property.agentId == null) return;

    // Vérifier si l'utilisateur est authentifié
    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthRequiredBottomSheet.show(context);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    messenger.showSnackBar(
      const SnackBar(content: Text('Ouverture de la conversation...')),
    );

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/',
        queryParameters: {
          'participant_id': property.agentId!,
          'brand_type': 'property',
          'brand_id': property.id,
          'brand_space': 'swa',
        },
      );

      final convData = response.data['conversation'] as Map<String, dynamic>?;
      if (convData == null || !mounted) return;

      final convId = convData['id']?.toString() ?? convData['_id']?.toString() ?? '';
      if (convId.isEmpty) return;

      final conversation = SwaConversation(
        id: convId,
        participantId: property.agentId!,
        participantName: property.agentName ?? 'Agent immobilier',
        lastMessage: '',
        createdAt: convData['created_at']?.toString() ?? DateTime.now().toIso8601String(),
        type: 'swa_property',
        context: convData,
        propertyId: property.id,
        propertyTitle: property.title,
      );

      messenger.hideCurrentSnackBar();
      nav.push(
        MaterialPageRoute(builder: (context) => SwaChatPage(conversation: conversation)),
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Impossible d\'ouvrir la conversation: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _toggleFavorite(Property property) async {
    try {
      if (_isFavorite) {
        await ref.read(swaFavoritesNotifierProvider.notifier).removeFavorite(property.id);
      } else {
        await ref.read(swaFavoritesNotifierProvider.notifier).addFavorite(property.id);
      }
      setState(() => _isFavorite = !_isFavorite);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isFavorite ? 'Ajouté aux favoris' : 'Retiré des favoris'),
          backgroundColor: SwaTheme.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: SwaTheme.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(swaPropertyProvider(widget.propertyId));
    return Scaffold(
      backgroundColor: SwaTheme.background,
      body: propertyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildErrorStateRv(e.toString()),
        data: (property) => property == null
            ? _buildNotFoundState()
            : _buildPropertyDetails(property),
      ),
    );
  }

  Widget _buildErrorStateRv(String message) {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: SwaTheme.textTertiary),
            const SizedBox(height: 16),
            Text('Erreur de chargement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(swaPropertyProvider(widget.propertyId)),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_outlined, size: 64, color: SwaTheme.textTertiary),
            const SizedBox(height: 16),
            Text('Propriété non trouvée', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
            const SizedBox(height: 8),
            Text('Cette propriété n\'existe pas ou a été supprimée', style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyDetails(Property property) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(property),
        _buildImageGallery(property),
        _buildPropertyInfo(property),
        _buildFeatures(property),
        _buildLocation(property),
        _buildAgentInfo(property),
        _buildBottomSpacing(),
      ],
    );
  }

  Widget _buildAppBar(Property property) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: SwaTheme.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? SwaTheme.error : SwaTheme.textPrimary,
          ),
          onPressed: () => _toggleFavorite(property),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildImageGallery(Property property) {
    return SliverToBoxAdapter(
      child: PropertyImageGallery(
        images: property.images,
        propertyTitle: property.title,
      ),
    );
  }

  Widget _buildPropertyInfo(Property property) {
    return SliverToBoxAdapter(
      child: Container(
        padding: SwaTheme.paddingMedium,
        color: SwaTheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre et prix
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: SwaTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        property.formattedPrice,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(property).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    property.statusLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(property),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Bouton voir l'espace de l'agent
            if (property.agentId != null && property.agentId!.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/space/${property.agentId}?highlight_property_id=${property.id}'),
                  icon: const Icon(Icons.store_outlined),
                  label: Text('Voir l\'espace de ${property.agentName ?? 'l\'agent'}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SwaTheme.primary,
                    side: const BorderSide(color: SwaTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            
            const SizedBox(height: 8),
            
            // Bouton de chat avec l'agent
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _contactAgentViaChat(property),
                icon: const Icon(Icons.chat),
                label: Text('Contacter ${property.agentName ?? 'l\'agent'}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SwaTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Détails de base
            Row(
              children: [
                _buildDetailChip(
                  icon: Icons.square_foot,
                  text: '${property.area.toInt()}m²',
                ),
                const SizedBox(width: 16),
                _buildDetailChip(
                  icon: Icons.bed_outlined,
                  text: '${property.bedrooms} chambres',
                ),
                const SizedBox(width: 16),
                _buildDetailChip(
                  icon: Icons.bathtub_outlined,
                  text: '${property.bathrooms} salles de bain',
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Description
            Text(
              'Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              property.description,
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: SwaTheme.textSecondary,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: SwaTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatures(Property property) {
    if (property.features.isEmpty) return const SliverToBoxAdapter();
    return SliverToBoxAdapter(
      child: Container(
        padding: SwaTheme.paddingMedium,
        color: SwaTheme.surface,
        child: PropertyFeaturesWidget(features: property.features),
      ),
    );
  }

  Widget _buildLocation(Property property) {
    return SliverToBoxAdapter(
      child: Container(
        padding: SwaTheme.paddingMedium,
        color: SwaTheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Localisation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: SwaTheme.textSecondary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    property.location.fullAddress,
                    style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentInfo(Property property) {
    final agentId = property.agentId;
    if (agentId == null || agentId.trim().isEmpty) return const SliverToBoxAdapter();

    final agentAsync = ref.watch(swaAgentByIdProvider(agentId));
    return SliverToBoxAdapter(
      child: Container(
        padding: SwaTheme.paddingMedium,
        color: SwaTheme.surface,
        child: agentAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (agentMap) {
            if (agentMap == null) return const SizedBox.shrink();
            try {
              final agent = Agent.fromJson(agentMap);
              return ContactAgentWidget(agent: agent, propertyId: property.id);
            } catch (_) {
              return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }

  Widget _buildBottomSpacing() {
    return const SliverToBoxAdapter(
      child: SizedBox(height: 100), // Espace pour les boutons flottants
    );
  }

  Color _getStatusColor(Property property) {
    switch (property.status) {
      case PropertyStatus.forSale:
        return SwaTheme.success;
      case PropertyStatus.forRent:
        return SwaTheme.info;
      case PropertyStatus.sold:
        return SwaTheme.warning;
      case PropertyStatus.rented:
        return SwaTheme.error;
      case PropertyStatus.pending:
        return SwaTheme.textSecondary;
      case PropertyStatus.available:
        return SwaTheme.success;
      case PropertyStatus.unavailable:
        return SwaTheme.textSecondary;
    }
  }
}