// Widget de grille de propriétés SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/config/swa_environment.dart';

class SwaPropertyGrid extends StatelessWidget {
  final List<Property> properties;
  final Function(Property) onPropertyTap;
  final ScrollController? controller;

  const SwaPropertyGrid({
    super.key,
    required this.properties,
    required this.onPropertyTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final crossAxisCount = screenWidth > 600 ? 3 : 2;
        final cardWidth = (screenWidth - 32 - (crossAxisCount - 1) * 12) / crossAxisCount;
        final imageHeight = cardWidth * 0.62;
        final contentHeight = 106.0;
        final cardHeight = imageHeight + contentHeight;

        return GridView.builder(
          controller: controller,
          padding: SwaTheme.paddingMedium,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: cardHeight,
          ),
          itemCount: properties.length,
          itemBuilder: (context, index) {
            final property = properties[index];
            return _PropertyCard(
              property: property,
              imageHeight: imageHeight,
              onTap: () => onPropertyTap(property),
            );
          },
        );
      },
    );
  }
}

class _PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  final double imageHeight;

  const _PropertyCard({
    required this.property,
    required this.onTap,
    required this.imageHeight,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image à hauteur fixe calculée
            SizedBox(
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: property.images.isNotEmpty
                        ? Image.network(
                            SwaAppConfig.mediaUrl(property.images.first),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: SwaTheme.surfaceVariant,
                              child: Icon(Icons.home_outlined, color: SwaTheme.textTertiary, size: 32),
                            ),
                          )
                        : Container(
                            color: SwaTheme.surfaceVariant,
                            child: Icon(Icons.home_outlined, color: SwaTheme.textTertiary, size: 32),
                          ),
                  ),
                  // Badge statut
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getStatusColor().withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_getStatusText(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  if (property.isPromoted)
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: SwaTheme.warning.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
                        child: const Text('PROMO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
                      ),
                    ),
                ],
              ),
            ),
            // Contenu texte — taille intrinsèque, pas d'Expanded
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    property.title,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${property.price.toStringAsFixed(0)} ${property.currency}',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: SwaTheme.primary),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.bed_outlined, size: 11, color: SwaTheme.textSecondary),
                      const SizedBox(width: 2),
                      Text('${property.bedrooms}', style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary)),
                      const SizedBox(width: 6),
                      Icon(Icons.bathroom_outlined, size: 11, color: SwaTheme.textSecondary),
                      const SizedBox(width: 2),
                      Text('${property.bathrooms}', style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary)),
                      const SizedBox(width: 6),
                      Icon(Icons.square_foot, size: 11, color: SwaTheme.textSecondary),
                      const SizedBox(width: 2),
                      Flexible(child: Text('${property.area.toStringAsFixed(0)}m²', style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 11, color: SwaTheme.textTertiary),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          property.location.city.isNotEmpty ? property.location.city : (property.location.address ?? ''),
                          style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (property.formattedDistance != null) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.near_me, size: 11, color: SwaTheme.primary),
                        const SizedBox(width: 2),
                        Text(
                          property.formattedDistance!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: SwaTheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
        return SwaTheme.textSecondary;
      case PropertyStatus.rented:
        return SwaTheme.textSecondary;
      default:
        return SwaTheme.primary;
    }
  }

  String _getStatusText() {
    switch (property.status) {
      case PropertyStatus.forSale:
        return 'À vendre';
      case PropertyStatus.forRent:
        return 'À louer';
      case PropertyStatus.sold:
        return 'Vendue';
      case PropertyStatus.rented:
        return 'Louée';
      default:
        return 'Disponible';
    }
  }
}