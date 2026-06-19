// Widget carte de propriété SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/config/swa_environment.dart';

class SwaPropertyCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Pas de width fixe en mode grille, la grille gère la largeur
        width: isCompact ? null : 300, // null pour s'adapter à la grille
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Permet à la colonne de s'adapter
          children: [
            _buildImageSection(),
            _buildContentSection(),
            if (showActions) _buildActionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      children: [
        Container(
          height: isCompact ? 140 : 160, // Réduit de 160/180 à 140/160
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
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
                  size: 40, // Réduit de 48 à 40
                  color: SwaTheme.textTertiary,
                )
              : null,
        ),
        _buildStatusBadge(),
        if (property.isPromoted) _buildPromotionBadge(),
        _buildFavoriteButton(),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getStatusColor().withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          property.statusLabel,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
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

  Widget _buildFavoriteButton() {
    return Positioned(
      bottom: 8,
      right: 8,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.favorite_border),
          color: SwaTheme.textSecondary,
          onPressed: () {
            // TODO: Ajouter aux favoris
          },
        ),
      ),
    );
  }

  Widget _buildContentSection() {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 12 : 16), // Padding réduit en mode compact
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTitle(),
          const SizedBox(height: 4),
          _buildPrice(),
          const SizedBox(height: 4), // Réduit de 6 à 4
          _buildDetails(),
          const SizedBox(height: 4), // Réduit de 6 à 4
          _buildLocation(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      property.title,
      style: TextStyle(
        fontSize: isCompact ? 14 : 16,
        fontWeight: FontWeight.w600,
        color: SwaTheme.textPrimary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPrice() {
    return Row(
      children: [
        Text(
          property.formattedPrice,
          style: TextStyle(
            fontSize: isCompact ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: SwaTheme.primary,
          ),
        ),
        if (property.isPromoted && property.discountPercentage != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: SwaTheme.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-${property.discountPercentage!.toInt()}%',
              style: TextStyle(
                fontSize: 12,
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
        const SizedBox(width: 16),
        _buildDetailItem(
          icon: Icons.bed_outlined,
          text: '${property.bedrooms}',
        ),
        const SizedBox(width: 16),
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

  Widget _buildLocation() {
    return Row(
      children: [
        Icon(
          Icons.location_on_outlined,
          size: 14,
          color: SwaTheme.textTertiary,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            property.location.fullAddress,
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.textTertiary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 12 : 16, 
        4, // Réduit de 8 à 4
        isCompact ? 12 : 16, 
        8, // Réduit de 12 à 8
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // TODO: Ouvrir le chat IDJOWLE
              },
              icon: Icon(Icons.chat_outlined, size: isCompact ? 14 : 16),
              label: Text('Contacter', style: TextStyle(fontSize: isCompact ? 12 : 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: SwaTheme.primary,
                side: BorderSide(color: SwaTheme.primary),
                padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 6),
                minimumSize: Size(0, isCompact ? 32 : 36), // Hauteur minimale réduite
              ),
            ),
          ),
          SizedBox(width: isCompact ? 8 : 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Ouvrir les détails
                onTap();
              },
              icon: Icon(Icons.visibility_outlined, size: isCompact ? 14 : 16),
              label: Text('Voir', style: TextStyle(fontSize: isCompact ? 12 : 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 6),
                minimumSize: Size(0, isCompact ? 32 : 36), // Hauteur minimale réduite
              ),
            ),
          ),
        ],
      ),
    );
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
    }
  }
}
