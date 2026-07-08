// Modal plein écran pour afficher tous les biens SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../properties/widgets/swa_property_grid.dart';

class SwaPropertiesFullScreenModal extends StatelessWidget {
  final String title;
  final List<Property> properties;
  final Function(Property) onPropertyTap;

  const SwaPropertiesFullScreenModal({
    super.key,
    required this.title,
    required this.properties,
    required this.onPropertyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: SwaTheme.background,
        appBar: AppBar(
          backgroundColor: SwaTheme.surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: SwaTheme.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: SwaTheme.textPrimary,
            ),
          ),
        ),
        body: properties.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home_outlined, size: 48, color: SwaTheme.textTertiary),
                    const SizedBox(height: 12),
                    Text(
                      'Aucune propriété disponible',
                      style: TextStyle(color: SwaTheme.textSecondary),
                    ),
                  ],
                ),
              )
            : SwaPropertyGrid(
                properties: properties,
                onPropertyTap: onPropertyTap,
              ),
      ),
    );
  }
}
