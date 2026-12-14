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
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/providers/swa_access_provider.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/services/auth_token_coordinator.dart';
import '../../../features/auth/presentation/widgets/auth_required_bottom_sheet.dart';
import '../../../features/communication/presentation/pages/swa_chat_page.dart';
import '../../../features/communication/data/models/swa_conversation_model.dart';
import '../../../features/cargo/presentation/pages/swa_cargo_page.dart';
import '../../../core/widgets/swa_refresh_indicator.dart';

class PropertyDetailPage extends ConsumerStatefulWidget {
  final String propertyId;

  const PropertyDetailPage({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyDetailPage> createState() => _PropertyDetailPageState();
}

class _PropertyDetailPageState extends ConsumerState<PropertyDetailPage> {
  bool _isFavorite = false;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    try {
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      if (token == null) return;
      final base = SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
      final response = await http.get(
        Uri.parse('$base/auth/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final body = json.decode(response.body) as Map<String, dynamic>;
        final userData = (body['user'] ?? body) as Map<String, dynamic>;
        final uid = (userData['id'] ?? userData['_id'])?.toString();
        if (uid != null && mounted) setState(() => _currentUserId = uid);
      }
    } catch (_) {}
  }

  Future<void> _deleteProperty(Property property) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la propriété'),
        content: Text(
          'Supprimer "${property.title}" ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Supprimer', style: TextStyle(color: SwaTheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      final base = SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
      final response = await http.delete(
        Uri.parse('$base/swa/properties/${property.id}'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        ref.invalidate(swaPropertiesProvider);
        context.pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Propriété supprimée')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${response.statusCode}'),
            backgroundColor: SwaTheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: SwaTheme.error,
          ),
        );
      }
    }
  }

  bool _canContactAgent(Property property) {
    // Masquer si pas d'agent
    if (property.agentId == null) return false;

    // Masquer si l'utilisateur est l'agent lui-même
    if (_currentUserId == property.agentId) return false;

    // TODO: Vérifier si l'utilisateur est membre de l'équipe de l'agent
    // Pour l'instant, on vérifie juste si c'est l'agent lui-même

    return true;
  }

  Widget _buildLiveButton(Property property) {
    return Consumer(
      builder: (context, ref, child) {
        final livePermissionAsync = ref.watch(
          livePermissionProvider(property.id),
        );

        return livePermissionAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (livePerm) {
            if (!livePerm.hasPermission) {
              return const SizedBox.shrink();
            }
            return ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Démarrage de la visite live...'),
                  ),
                );
                // TODO: Implémenter le démarrage de la visite live
              },
              icon: const Icon(Icons.videocam_outlined, size: 16),
              label: const Text('Visite live'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _contactAgentViaChat(Property property) async {
    if (property.agentId == null) return;

    // Vérifier si l'utilisateur est authentifié
    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthRequiredBottomSheet.show(context);
      return;
    }

    // S'assurer que le token est frais avant d'appeler l'API
    final freshToken = await AuthTokenCoordinator.ensureFreshAccessToken();
    if (freshToken == null || freshToken.isEmpty) {
      if (mounted) {
        await AuthRequiredBottomSheet.show(context);
      }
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
        data: {
          'participant_id': property.agentId!,
          'brand': {
            'brandType': 'property',
            'brandId': property.id,
            'space': 'swa',
          },
          'product': {
            'id': property.id,
            'type': 'property',
            'title': property.title,
            'image': property.images.isNotEmpty ? property.images[0] : null,
            'price': property.formattedPrice,
            'currency': 'XOF',
          },
        },
      );

      final convData = response.data['conversation'] as Map<String, dynamic>?;
      if (convData == null || !mounted) return;

      final convId =
          convData['id']?.toString() ?? convData['_id']?.toString() ?? '';
      if (convId.isEmpty) return;

      final conversation = SwaConversation(
        id: convId,
        participantId: property.agentId!,
        participantName: property.agentName ?? 'Agent immobilier',
        lastMessage: '',
        createdAt:
            convData['created_at']?.toString() ??
            DateTime.now().toIso8601String(),
        type: 'swa_property',
        context: convData,
        propertyId: property.id,
        propertyTitle: property.title,
        propertyPrice: property.formattedPrice,
        propertyImage: property.images.isNotEmpty
            ? property.images.first
            : null,
      );

      messenger.hideCurrentSnackBar();
      nav.push(
        MaterialPageRoute(
          builder: (context) => SwaChatPage(conversation: conversation),
        ),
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

  void _openCargoPage() {
    context.push('/cargo');
  }

  Future<void> _toggleFavorite(Property property) async {
    try {
      if (_isFavorite) {
        await ref
            .read(swaFavoritesNotifierProvider.notifier)
            .removeFavorite(property.id);
      } else {
        await ref
            .read(swaFavoritesNotifierProvider.notifier)
            .addFavorite(property.id);
      }
      setState(() => _isFavorite = !_isFavorite);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isFavorite ? 'Ajouté aux favoris' : 'Retiré des favoris',
            ),
            backgroundColor: SwaTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: SwaTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(swaPropertyProvider(widget.propertyId));
    return Scaffold(
      backgroundColor: SwaTheme.background,
      body: SwaRefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(swaPropertyProvider(widget.propertyId)),
        child: propertyAsync.when(
          loading: () =>
              _scrollable(const Center(child: CircularProgressIndicator())),
          error: (e, _) => _scrollable(_buildErrorStateRv(e.toString())),
          data: (property) => property == null
              ? _scrollable(_buildNotFoundState())
              : _buildPropertyDetails(property),
        ),
      ),
    );
  }

  /// Rend un état non-scrollable compatible avec le pull-to-refresh.
  Widget _scrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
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
              message,
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.invalidate(swaPropertyProvider(widget.propertyId)),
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
            Text(
              'Propriété non trouvée',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cette propriété n\'existe pas ou a été supprimée',
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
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
    final accessAsync = ref.watch(swaAccessProvider);
    final canEdit =
        _currentUserId != null &&
        (_currentUserId == property.ownerId ||
            _currentUserId == property.agentId ||
            accessAsync.whenOrNull(data: (a) => a.canPublish) == true);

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
        if (canEdit) ...[
          IconButton(
            icon: Icon(Icons.edit_outlined, color: SwaTheme.primary, size: 22),
            tooltip: 'Modifier',
            onPressed: () => context.push('/edit-property/${property.id}'),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: SwaTheme.error, size: 22),
            tooltip: 'Supprimer',
            onPressed: () => _deleteProperty(property),
          ),
        ],
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? SwaTheme.error : SwaTheme.textPrimary,
          ),
          onPressed: () => _toggleFavorite(property),
        ),
        IconButton(icon: const Icon(Icons.share), onPressed: () {}),
      ],
    );
  }

  Widget _buildImageGallery(Property property) {
    return SliverToBoxAdapter(
      child: PropertyImageGallery(
        images: property.images,
        videos: property.videos,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
                  onPressed: () => context.go(
                    '/space/${property.agentId}?highlight_property_id=${property.id}',
                  ),
                  icon: const Icon(Icons.store_outlined),
                  label: Text(
                    'Voir l\'espace de ${property.agentName ?? 'l\'agent'}',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SwaTheme.primary,
                    side: const BorderSide(color: SwaTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            // Boutons d'action: Chat, Transport et Live
            Row(
              children: [
                if (_canContactAgent(property))
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _contactAgentViaChat(property),
                      icon: const Icon(Icons.chat),
                      label: Text(
                        'Contacter ${property.agentName ?? 'l\'agent'}',
                      ),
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
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openCargoPage,
                    icon: const Icon(Icons.local_shipping),
                    label: const Text('Transport'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SwaTheme.primary,
                      side: BorderSide(color: SwaTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Bouton visite live (pour membres équipe Sika avec permission)
            _buildLiveButton(property),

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
        Icon(icon, size: 16, color: SwaTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary),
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
            Text(
              'Localisation',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: SwaTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    property.location.fullAddress,
                    style: TextStyle(
                      fontSize: 14,
                      color: SwaTheme.textSecondary,
                    ),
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
    // Masquer si l'utilisateur ne peut pas contacter l'agent
    if (!_canContactAgent(property)) return const SliverToBoxAdapter();

    final agentId = property.agentId;
    final agentAsync = ref.watch(swaAgentByIdProvider(agentId!));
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
              return ContactAgentWidget(
                agent: agent,
                propertyId: property.id,
                propertyTitle: property.title,
                propertyPrice: property.formattedPrice,
                propertyImage: property.images.isNotEmpty
                    ? property.images.first
                    : null,
              );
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
      case PropertyStatus.underContract:
        return SwaTheme.warning;
      case PropertyStatus.reserved:
        return SwaTheme.secondary;
    }
  }
}
