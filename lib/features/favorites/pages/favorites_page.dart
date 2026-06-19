// Page des favoris SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../../properties/widgets/swa_property_grid.dart';
import '../../../core/widgets/swa_app_bar.dart';

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  Future<void> _removeFavorite(String propertyId) async {
    await ref.read(swaFavoritesNotifierProvider.notifier).removeFavorite(propertyId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Propriété retirée des favoris'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          if ((ref.watch(swaFavoritesNotifierProvider).valueOrNull ?? []).isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _showClearAllDialog,
              tooltip: 'Effacer tous les favoris',
            ),
        ],
      ),
      body: ref.watch(swaFavoritesNotifierProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              const Text('Erreur de chargement'),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => ref.read(swaFavoritesNotifierProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (favorites) => favorites.isEmpty
            ? _buildEmptyState()
            : SwaPropertyGrid(
                properties: favorites,
                onPropertyTap: (property) =>
                    Navigator.of(context).pushNamed('/property/${property.id}'),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_outline,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun favori',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les propriétés que vous aimez apparaîtront ici',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Naviguer vers la recherche
                Navigator.of(context).pushNamed('/search');
              },
              icon: const Icon(Icons.search),
              label: const Text('Rechercher des propriétés'),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer tous les favoris'),
        content: const Text(
          'Êtes-vous sûr de vouloir retirer toutes les propriétés de vos favoris ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearAllFavorites();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SwaTheme.error,
            ),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllFavorites() async {
    final favorites = ref.read(swaFavoritesNotifierProvider).valueOrNull ?? [];
    final notifier = ref.read(swaFavoritesNotifierProvider.notifier);
    for (final property in favorites) {
      await notifier.removeFavorite(property.id);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tous les favoris ont été effacés'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
