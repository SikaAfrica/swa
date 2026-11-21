// Page de liste des propriétés SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/services/swa_api_service.dart';
import '../widgets/swa_property_grid.dart';
import '../widgets/swa_property_filters.dart';

class PropertiesListPage extends ConsumerStatefulWidget {
  const PropertiesListPage({super.key});

  @override
  ConsumerState<PropertiesListPage> createState() => _PropertiesListPageState();
}

class _PropertiesListPageState extends ConsumerState<PropertiesListPage> {
  final SwaApiService _apiService = SwaApiService();
  
  List<Property> _properties = [];
  bool _isLoading = true;
  bool _isSearching = false;
  String _searchQuery = '';
  PropertySearchParams _searchParams = const PropertySearchParams();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiService.getProperties(params: _searchParams);
      if (response.success && response.data != null) {
        setState(() {
          _properties = response.data!;
        });
      }
    } catch (e) {
      print('Error loading properties: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchProperties(String query) async {
    setState(() {
      _isSearching = true;
      _searchQuery = query;
    });

    try {
      final response = await _apiService.searchProperties(
        query: query,
        params: _searchParams,
      );
      if (response.success && response.data != null) {
        setState(() {
          _properties = response.data!;
        });
      }
    } catch (e) {
      print('Error searching properties: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _applyFilters(PropertySearchParams params) {
    setState(() {
      _searchParams = params;
      _showFilters = false;
    });
    _loadProperties();
  }

  void _clearFilters() {
    setState(() {
      _searchParams = const PropertySearchParams();
      _searchQuery = '';
    });
    _loadProperties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Propriétés'),
        backgroundColor: SwaTheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_list : Icons.filter_list_outlined,
              color: SwaTheme.primary,
            ),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: SwaTheme.paddingMedium,
            color: SwaTheme.surface,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher une propriété...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                          _loadProperties();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: SwaTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: SwaTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: SwaTheme.primary, width: 2),
                ),
              ),
              onChanged: (value) {
                if (value.length > 2) {
                  _searchProperties(value);
                } else if (value.isEmpty) {
                  _loadProperties();
                }
              },
            ),
          ),

          // Filtres
          if (_showFilters)
            Container(
              padding: SwaTheme.paddingMedium,
              color: SwaTheme.surfaceVariant,
              child: SwaPropertyFilters(
                initialParams: _searchParams,
                onApply: _applyFilters,
                onClear: _clearFilters,
              ),
            ),

          // Liste des propriétés
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadProperties,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _isSearching
                      ? const Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(width: 16),
                              Text('Recherche en cours...'),
                            ],
                          ),
                        )
                      : _properties.isEmpty
                          ? _buildEmptyState()
                          : SwaPropertyGrid(
                              properties: _properties,
                              onPropertyTap: (property) {
                                context.go('/property/${property.id}');
                              },
                            ),
            ),
          ),
        ],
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
              Icons.search_off,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Aucun résultat trouvé'
                  : 'Aucune propriété disponible',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Essayez de modifier votre recherche'
                  : 'Les propriétés apparaîtront ici',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _clearFilters,
                child: const Text('Effacer la recherche'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
