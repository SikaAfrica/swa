// Widget des caractéristiques d'une propriété
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';

class PropertyFeaturesWidget extends StatelessWidget {
  final List<String> features;
  
  const PropertyFeaturesWidget({
    super.key,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Caractéristiques',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: SwaTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: features.map((feature) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: SwaTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: SwaTheme.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getFeatureIcon(feature),
                    size: 16,
                    color: SwaTheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    feature,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: SwaTheme.primary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  IconData _getFeatureIcon(String feature) {
    final featureLower = feature.toLowerCase();
    
    if (featureLower.contains('piscine')) return Icons.pool;
    if (featureLower.contains('jardin')) return Icons.yard;
    if (featureLower.contains('garage') || featureLower.contains('parking')) return Icons.local_parking;
    if (featureLower.contains('ascenseur')) return Icons.elevator;
    if (featureLower.contains('balcon')) return Icons.balcony;
    if (featureLower.contains('terrasse')) return Icons.deck;
    if (featureLower.contains('climatisation') || featureLower.contains('ac')) return Icons.ac_unit;
    if (featureLower.contains('chauffage')) return Icons.thermostat;
    if (featureLower.contains('sécurité') || featureLower.contains('alarme')) return Icons.security;
    if (featureLower.contains('wifi') || featureLower.contains('internet')) return Icons.wifi;
    if (featureLower.contains('meublé')) return Icons.chair;
    if (featureLower.contains('cuisine')) return Icons.kitchen;
    if (featureLower.contains('salle de bain')) return Icons.bathtub;
    if (featureLower.contains('chambre')) return Icons.bed;
    if (featureLower.contains('salon')) return Icons.living;
    if (featureLower.contains('bureau')) return Icons.work;
    if (featureLower.contains('cave')) return Icons.wine_bar;
    if (featureLower.contains('grenier')) return Icons.stairs;
    if (featureLower.contains('véranda')) return Icons.balcony;
    if (featureLower.contains('loggia')) return Icons.balcony;
    
    return Icons.check_circle_outline;
  }
}