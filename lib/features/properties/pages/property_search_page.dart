// Page de recherche de propriétés SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/swa_property_grid.dart';
import '../../../../core/widgets/swa_app_bar.dart';

class PropertySearchPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  const PropertySearchPage({super.key, this.initialQuery});

  @override
  ConsumerState<PropertySearchPage> createState() => _PropertySearchPageState();
}

class _PropertySearchPageState extends ConsumerState<PropertySearchPage> {
  static const List<double> _radiusOptions = [1, 2, 5, 10, 25];

  final ScrollController _scrollController = ScrollController();
  double _radiusKm = 5;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(swaSearchParamsProvider.notifier).state =
            PropertySearchParams(query: widget.initialQuery);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Clé de famille = filtres avec page=1 (la page courante est gérée par le notifier).
  PropertySearchParams get _key =>
      ref.read(swaSearchParamsProvider).copyWith(page: 1);

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(swaPropertiesPaginatedProvider(_key).notifier).loadMore();
    }
  }

  Future<void> _toggleGeoSearch(bool enable) async {
    final notifier = ref.read(swaSearchParamsProvider.notifier);
    if (!enable) {
      notifier.state = notifier.state.withoutGeo();
      return;
    }

    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Veuillez activer la localisation GPS');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Permission de localisation refusée');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      notifier.state = notifier.state.copyWith(
        lat: position.latitude,
        lng: position.longitude,
        radiusKm: _radiusKm,
        page: 1,
      );
    } catch (e) {
      _showMessage('Impossible de récupérer votre position');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _changeRadius(double radius) {
    setState(() => _radiusKm = radius);
    final notifier = ref.read(swaSearchParamsProvider.notifier);
    if (notifier.state.hasGeoSearch) {
      notifier.state = notifier.state.copyWith(radiusKm: radius, page: 1);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final params = ref.watch(swaSearchParamsProvider);
    final key = params.copyWith(page: 1);
    final state = ref.watch(swaPropertiesPaginatedProvider(key));
    final geoActive = params.hasGeoSearch;

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(),
      body: Column(
        children: [
          _buildGeoBar(geoActive, state),
          Expanded(
            child: _buildBody(state, key),
          ),
        ],
      ),
    );
  }

  Widget _buildGeoBar(bool geoActive, SwaPropertiesPageState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: SwaTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed:
                      _locating ? null : () => _toggleGeoSearch(!geoActive),
                  icon: _locating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(geoActive ? Icons.close : Icons.near_me),
                  label: Text(
                    geoActive
                        ? 'Désactiver la recherche par proximité'
                        : 'Rechercher autour de moi',
                  ),
                ),
              ),
              if (!state.isLoading && state.meta != null) ...[
                const SizedBox(width: 8),
                Text(
                  '${state.total} résultat${state.total > 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: SwaTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (geoActive)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text('Rayon : ',
                      style: TextStyle(
                          fontSize: 12, color: SwaTheme.textSecondary)),
                  for (final r in _radiusOptions) ...[
                    ChoiceChip(
                      label: Text('${r.toStringAsFixed(0)} km'),
                      selected: _radiusKm == r,
                      onSelected: (_) => _changeRadius(r),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(SwaPropertiesPageState state, PropertySearchParams key) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.items.isEmpty) {
      return _buildErrorState(
        () => ref.read(swaPropertiesPaginatedProvider(key).notifier).refresh(),
      );
    }
    if (state.items.isEmpty) {
      return _buildEmptyState(key.query);
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(swaPropertiesPaginatedProvider(key).notifier).refresh(),
      child: Column(
        children: [
          Expanded(
            child: SwaPropertyGrid(
              controller: _scrollController,
              properties: state.items,
              onPropertyTap: (property) => context.go('/property/${property.id}'),
            ),
          ),
          if (state.isLoadingMore)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (!state.hasMore)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Fin des résultats',
                style: TextStyle(fontSize: 12, color: SwaTheme.textTertiary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(VoidCallback onRetry) {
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
