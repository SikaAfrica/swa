// Widget propriétés en vedette SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import 'swa_property_card.dart';

class SwaFeaturedProperties extends StatelessWidget {
  final List<Property> properties;
  final Function(Property) onPropertyTap;

  const SwaFeaturedProperties({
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
      height: 200,
      padding: SwaTheme.paddingLarge,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.star_outline,
            size: 48,
            color: SwaTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune propriété en vedette',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les propriétés promues apparaîtront ici',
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

// Widget carousel de propriétés
class SwaPropertyCarousel extends StatefulWidget {
  final List<Property> properties;
  final Function(Property) onPropertyTap;
  final double height;

  const SwaPropertyCarousel({
    super.key,
    required this.properties,
    required this.onPropertyTap,
    this.height = 300,
  });

  @override
  State<SwaPropertyCarousel> createState() => _SwaPropertyCarouselState();
}

class _SwaPropertyCarouselState extends State<SwaPropertyCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.8);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.properties.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: widget.properties.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SwaPropertyCard(
                  property: widget.properties[index],
                  onTap: () => widget.onPropertyTap(widget.properties[index]),
                ),
              );
            },
          ),
        ),
        if (widget.properties.length > 1) ...[
          const SizedBox(height: 16),
          _buildPageIndicator(),
        ],
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.properties.length,
        (index) => Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: index == _currentIndex
                ? SwaTheme.primary
                : SwaTheme.textTertiary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: widget.height,
      padding: SwaTheme.paddingLarge,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.star_outline,
            size: 48,
            color: SwaTheme.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune propriété disponible',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les propriétés en vedette apparaîtront ici',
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

// Widget grille de propriétés
class SwaPropertyGrid extends StatelessWidget {
  final List<Property> properties;
  final Function(Property) onPropertyTap;
  final int crossAxisCount;
  final double childAspectRatio;

  const SwaPropertyGrid({
    super.key,
    required this.properties,
    required this.onPropertyTap,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.75,
  });

  @override
  Widget build(BuildContext context) {
    if (properties.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: properties.length,
      itemBuilder: (context, index) {
        return SwaPropertyCard(
          property: properties[index],
          onTap: () => onPropertyTap(properties[index]),
          isCompact: true,
        );
      },
    );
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
            'Aucune propriété trouvée',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Essayez de modifier vos critères de recherche',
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
