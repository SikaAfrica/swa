// Widget galerie d'images pour les propriétés
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/widgets/swa_image_viewer.dart';

class PropertyImageGallery extends StatefulWidget {
  final List<String> images;
  final String propertyTitle;
  
  const PropertyImageGallery({
    super.key,
    required this.images,
    required this.propertyTitle,
  });

  @override
  State<PropertyImageGallery> createState() => _PropertyImageGalleryState();
}

class _PropertyImageGalleryState extends State<PropertyImageGallery> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return _buildPlaceholder();
    }

    return Container(
      height: 300,
      child: Stack(
        children: [
          // Galerie d'images
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: SwaAppConfig.mediaUrl(widget.images[index]),
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: SwaTheme.surfaceVariant,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: SwaTheme.primary,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: SwaTheme.surfaceVariant,
                  child: Icon(
                    Icons.image_not_supported,
                    size: 48,
                    color: SwaTheme.textTertiary,
                  ),
                ),
              );
            },
          ),
          
          // Indicateurs de page
          if (widget.images.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
          
          // Icône œil pour ouvrir la visionneuse plein écran
          Positioned(
            bottom: 12,
            right: 12,
            child: GestureDetector(
              onTap: () => SwaImageViewer.show(context, widget.images, initialIndex: _currentIndex),
              child: const Icon(
                Icons.visibility_outlined,
                color: Colors.black,
                size: 22,
              ),
            ),
          ),

          // Compteur d'images
          if (widget.images.length > 1)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 300,
      color: SwaTheme.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_outlined,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune image disponible',
              style: TextStyle(
                fontSize: 16,
                color: SwaTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.propertyTitle,
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}