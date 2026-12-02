// Widget carte de propriété SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/utils/swa_time_utils.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/swa_image_viewer.dart';
import '../../../core/guards/auth_guard.dart';
import '../../../core/widgets/auth_bottom_sheet.dart';
import '../../communication/data/models/swa_conversation_model.dart';
import '../../communication/presentation/pages/swa_chat_page.dart';

class SwaPropertyCard extends ConsumerWidget {
  final Property property;
  final VoidCallback onTap;
  final bool showActions;
  final bool isCompact;

  const SwaPropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    this.showActions = true,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isCompact ? null : null,
        constraints: BoxConstraints(
          minHeight: isCompact ? 160 : 200,
        ),
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildBackgroundImage(),
            _buildStatusBadge(),
            if (property.isLive) _buildLiveBadge(),
            if (property.isPromoted) _buildPromotionBadge(),
            _buildFavoriteButton(),
            _buildContentOverlay(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: SwaTheme.borderRadius,
        image: property.images.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(
                  SwaAppConfig.mediaUrl(property.images.first),
                ),
                fit: BoxFit.cover,
              )
            : null,
        color: property.images.isEmpty ? SwaTheme.surfaceVariant : null,
      ),
      child: property.images.isEmpty
          ? Icon(
              Icons.home_outlined,
              size: 32,
              color: SwaTheme.textTertiary,
            )
          : null,
    );
  }

  Widget _buildContentOverlay(BuildContext context, WidgetRef ref) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(12),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.7),
              Colors.black.withOpacity(0.85),
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        padding: EdgeInsets.all(isCompact ? 4 : 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTitle(),
            const SizedBox(height: 2),
            _buildPrice(),
            const SizedBox(height: 2),
            if (!isCompact) ...[
              _buildDetails(),
              const SizedBox(height: 2),
            ],
            _buildLocation(),
            if (showActions) ...[
              const SizedBox(height: 8),
              _buildActionsSection(context, ref),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Positioned(
      top: 6,
      left: 6,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isCompact ? 5 : 8, vertical: 3),
        decoration: BoxDecoration(
          color: _getStatusColor().withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          property.statusLabel,
          style: TextStyle(
            color: Colors.white,
            fontSize: isCompact ? 9 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildPromotionBadge() {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: SwaTheme.warning,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'PROMO',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'LIVE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteButton() {
    return Consumer(
      builder: (context, ref, child) {
        return Positioned(
          top: 8,
          right: property.isPromoted ? 60 : 8, // Décalé si badge promo présent
          child: IconButton(
            icon: const Icon(Icons.favorite_border),
            color: Colors.white,
            onPressed: () async {
              // Vérifier l'authentification avant d'ajouter aux favoris
              final isAuthenticated = await AuthGuard.requireAuth(context, ref);
              
              if (isAuthenticated) {
                final notifier = ref.read(swaFavoritesNotifierProvider.notifier);
                notifier.addFavorite(property.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Ajouté aux favoris'),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildContentSection() {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 8 : 12), // Padding réduit
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitle(),
          const SizedBox(height: 2),
          _buildPrice(),
          const SizedBox(height: 2),
          // En mode compact, ne pas afficher les détails (surface, chambres, salles de bain)
          if (!isCompact) ...[
            _buildDetails(),
            const SizedBox(height: 2),
          ],
          _buildLocation(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      property.title,
      style: TextStyle(
        fontSize: isCompact ? 11 : 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      maxLines: isCompact ? 1 : 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPrice() {
    return Row(
      children: [
        Flexible(
          child: Text(
            property.formattedPrice,
            style: TextStyle(
              fontSize: isCompact ? 12 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (property.isPromoted && property.discountPercentage != null) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: SwaTheme.warning.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-${property.discountPercentage!.toInt()}%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: SwaTheme.warning,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetails() {
    return Row(
      children: [
        _buildDetailItem(
          icon: Icons.square_foot,
          text: '${property.area.toInt()}m²',
        ),
        const SizedBox(width: 8),
        _buildDetailItem(
          icon: Icons.bed_outlined,
          text: '${property.bedrooms}',
        ),
        const SizedBox(width: 8),
        _buildDetailItem(
          icon: Icons.bathtub_outlined,
          text: '${property.bathrooms}',
        ),
      ],
    );
  }

  Widget _buildDetailItem({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Colors.white70,
        ),
        const SizedBox(width: 2),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        Icon(
          Icons.location_on_outlined,
          size: isCompact ? 10 : 14,
          color: Colors.white60,
        ),
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            property.location.fullAddress,
            style: TextStyle(
              fontSize: isCompact ? 9 : 12,
              color: Colors.white60,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isCompact)
          Text(
            formatShortDuration(property.createdAt),
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white60,
            ),
          ),
      ],
    );
  }

  Widget _buildActionsSection(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 8 : 12, 
        4, 
        isCompact ? 8 : 12, 
        8, 
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _openIdjowleChat(context, ref),
            child: Icon(
              Icons.chat_outlined, 
              size: isCompact ? 20 : 24,
              color: Colors.white,
            ),
          ),
          if (!isCompact)
            Text(
              formatSmartDuration(property.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
          GestureDetector(
            onTap: () {
              if (property.images.isNotEmpty) {
                SwaImageViewer.show(context, property.images);
              }
            },
            child: Icon(
              Icons.visibility_outlined,
              size: isCompact ? 20 : 24,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openIdjowleChat(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthBottomSheet.show(context);
      return;
    }

    final currentUserId = authState.user?.id;
    final agentId = property.agentId;
    if (agentId == null || agentId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun agent disponible pour ce bien')),
      );
      return;
    }
    if (currentUserId != null && currentUserId == agentId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous ne pouvez pas contacter votre propre bien')),
      );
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
          'participant_id': agentId,
          'brand_type': 'property',
          'brand_id': property.id,
          'brand_space': 'swa',
        },
      );

      final convData = response.data['conversation'] as Map<String, dynamic>?;
      if (convData == null) return;

      final convId = convData['id']?.toString() ?? convData['_id']?.toString() ?? '';
      if (convId.isEmpty) return;

      final conversation = SwaConversation(
        id: convId,
        participantId: agentId,
        participantName: property.agentName ?? 'Agent',
        lastMessage: '',
        createdAt: convData['created_at']?.toString() ?? DateTime.now().toIso8601String(),
        type: 'swa_property',
        context: convData,
        propertyId: property.id,
        propertyTitle: property.title,
        propertyPrice: property.formattedPrice,
        propertyImage: property.images.isNotEmpty ? property.images.first : null,
      );

      messenger.hideCurrentSnackBar();
      nav.push(
        MaterialPageRoute(builder: (_) => SwaChatPage(conversation: conversation)),
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Impossible d\'ouvrir la conversation: $e'),
          backgroundColor: SwaTheme.error,
        ),
      );
    }
  }

  Color _getStatusColor() {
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

