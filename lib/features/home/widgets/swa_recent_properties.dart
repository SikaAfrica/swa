// Widget propriétés récentes SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import 'swa_property_card.dart';

class SwaRecentProperties extends StatelessWidget {
  final List<Property> properties;
  final Function(Property) onPropertyTap;

  const SwaRecentProperties({
    super.key,
    required this.properties,
    required this.onPropertyTap,
  });

  @override
  Widget build(BuildContext context) {
    if (properties.isEmpty) {
      return _buildEmptyState();
    }

    // Calculer le nombre de colonnes selon la taille de l'écran
    final crossAxisCount = _getCrossAxisCount(context);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: _getChildAspectRatio(context),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: properties.length,
      itemBuilder: (context, index) {
        return SwaPropertyCard(
          property: properties[index],
          onTap: () => onPropertyTap(properties[index]),
          isCompact: crossAxisCount > 1, // Mode compact pour grilles multi-colonnes
        );
      },
    );
  }

  /// Calculer le nombre de colonnes selon la taille de l'écran
  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    // Desktop large (> 1400px) : 6 colonnes
    if (width > 1400) {
      return 6;
    }
    // Desktop moyen (1200-1400px) : 4 colonnes
    if (width > 1200) {
      return 4;
    }
    // Desktop petit / Tablette large (900-1200px) : 3 colonnes
    if (width > 900) {
      return 3;
    }
    // Tablette mini (600-900px) : 2 colonnes
    if (width > 600) {
      return 2;
    }
    // Mobile (< 600px) : 1 colonne
    return 1;
  }

  /// Calculer le ratio d'aspect selon la taille de l'écran
  double _getChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    // Desktop : ratio plus large
    if (width > 1200) {
      return 0.7;
    }
    // Tablette : ratio moyen
    if (width > 600) {
      return 0.75;
    }
    // Mobile : ratio plus étroit pour une meilleure lisibilité
    return 0.85;
  }

  Widget _buildEmptyState() {
    return Container(
      padding: SwaTheme.paddingLarge,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        children: [
          Icon(
            Icons.home_outlined,
            size: 48,
            color: SwaTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune propriété récente',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les nouvelles propriétés apparaîtront ici',
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Widget liste de propriétés (ancien format - conservé pour référence)
// @deprecated Utiliser SwaPropertyCard avec une grille responsive à la place
/*
class SwaPropertyListTile extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;

  const SwaPropertyListTile({
    super.key,
    required this.property,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Row(
          children: [
            // Image
            Container(
              width: 100,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                image: property.images.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(property.images.first),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: property.images.isEmpty ? SwaTheme.surfaceVariant : null,
              ),
              child: property.images.isEmpty
                  ? Icon(
                      Icons.home_outlined,
                      color: SwaTheme.textTertiary,
                      size: 32,
                    )
                  : null,
            ),
            
            // Contenu
            Expanded(
              child: Padding(
                padding: SwaTheme.paddingMedium,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Titre et statut
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            property.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: SwaTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            property.statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _getStatusColor(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Prix
                    Text(
                      property.formattedPrice,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.primary,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Détails
                    Row(
                      children: [
                        _buildDetailChip(
                          icon: Icons.square_foot,
                          text: '${property.area.toInt()}m²',
                        ),
                        const SizedBox(width: 8),
                        _buildDetailChip(
                          icon: Icons.bed_outlined,
                          text: '${property.bedrooms}',
                        ),
                        const SizedBox(width: 8),
                        _buildDetailChip(
                          icon: Icons.bathtub_outlined,
                          text: '${property.bathrooms}',
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Localisation
                    Row(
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
                    ),
                  ],
                ),
              ),
            ),
            
            // Actions
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.favorite_border,
                      color: SwaTheme.textSecondary,
                    ),
                    onPressed: () {
                      // TODO: Ajouter aux favoris
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.chat_outlined,
                      color: SwaTheme.primary,
                    ),
                    onPressed: () {
                      // TODO: Ouvrir le chat
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: SwaTheme.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: SwaTheme.textSecondary,
              fontWeight: FontWeight.w500,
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
    }
  }
}
*/
