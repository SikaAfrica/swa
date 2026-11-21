// Page de recherche de propriétés SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/swa_property_filters.dart';
import '../widgets/swa_property_grid.dart';
import '../widgets/swa_search_bar.dart';
import '../widgets/property_filters_modal.dart';
import '../../../../core/widgets/swa_app_bar.dart';


class PropertySearchPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  const PropertySearchPage({super.key, this.initialQuery});

  @override
  ConsumerState<PropertySearchPage> createState() => _PropertySearchPageState();
}

class _PropertySearchPageState extends ConsumerState<PropertySearchPage> {
  bool _showFilters = false;
  Map<String, dynamic> _currentFilters = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(swaSearchParamsProvider.notifier).state =
            PropertySearchParams(query: widget.initialQuery);
      });
    }
  }

  void _applyFilters(PropertySearchParams filters) {
    ref.read(swaSearchParamsProvider.notifier).state = filters;
    setState(() => _showFilters = false);
  }

  void _clearFilters() {
    ref.read(swaSearchParamsProvider.notifier).state = const PropertySearchParams();
    setState(() => _showFilters = false);
  }

  void _openFilters() {
    showPropertyFiltersModal(
      context,
      _currentFilters,
      (filters) {
        setState(() => _currentFilters = filters);
        // Convertir les filtres en PropertySearchParams
        final params = PropertySearchParams(
          query: ref.read(swaSearchParamsProvider).query,
          minPrice: filters['minPrice'],
          maxPrice: filters['maxPrice'],
          minBedrooms: filters['minBedrooms'],
          maxBedrooms: filters['maxBedrooms'],
          city: filters['location'],
        );
        _applyFilters(params);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = ref.watch(swaSearchParamsProvider);
    final propertiesAsync = ref.watch(swaPropertiesProvider(params));

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: SwaSearchBar(
              hintText: 'Rechercher une propriété...',
              onSearch: (query) {
                ref.read(swaSearchParamsProvider.notifier).state =
                    PropertySearchParams(query: query);
              },
              onFilter: _openFilters,
            ),
          ),
          Expanded(
            child: propertiesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _buildErrorState(
                error.toString(),
                () => ref.invalidate(swaPropertiesProvider(params)),
              ),
              data: (properties) => properties.isEmpty
                  ? _buildEmptyState(params.query)
                  : SwaPropertyGrid(
                      properties: properties,
                      onPropertyTap: (property) =>
                          context.go('/property/${property.id}'),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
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
              'Une erreur est survenue',
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String? query) {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: SwaTheme.textTertiary),
            const SizedBox(height: 16),
            Text(
              query != null && query.isNotEmpty ? 'Aucun résultat' : 'Aucune propriété',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              query != null && query.isNotEmpty
                  ? 'Essayez avec d\'autres mots-clés'
                  : 'Aucune propriété disponible pour le moment',
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (query != null && query.isNotEmpty) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => ref
                    .read(swaSearchParamsProvider.notifier)
                    .state = const PropertySearchParams(),
                icon: const Icon(Icons.clear),
                label: const Text('Effacer la recherche'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
