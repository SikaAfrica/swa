// Widget de filtres de propriétés SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';

class SwaPropertyFilters extends StatefulWidget {
  final PropertySearchParams initialParams;
  final Function(PropertySearchParams) onApply;
  final VoidCallback? onClear;

  const SwaPropertyFilters({
    super.key,
    required this.initialParams,
    required this.onApply,
    this.onClear,
  });

  @override
  State<SwaPropertyFilters> createState() => _SwaPropertyFiltersState();
}

class _SwaPropertyFiltersState extends State<SwaPropertyFilters> {
  late PropertySearchParams _params;
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  final _minAreaController = TextEditingController();
  final _maxAreaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _params = widget.initialParams;
    _initializeControllers();
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minAreaController.dispose();
    _maxAreaController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    _minPriceController.text = _params.minPrice?.toString() ?? '';
    _maxPriceController.text = _params.maxPrice?.toString() ?? '';
    _minAreaController.text = _params.minArea?.toString() ?? '';
    _maxAreaController.text = _params.maxArea?.toString() ?? '';
  }

  void _applyFilters() {
    widget.onApply(_params);
  }

  void _clearFilters() {
    setState(() {
      _params = PropertySearchParams();
      _initializeControllers();
    });
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: SwaTheme.paddingMedium,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filtres',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: SwaTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Effacer'),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Type de propriété
          Text(
            'Type de propriété',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: PropertyType.values.map((type) {
              final isSelected = _params.propertyTypes?.contains(type) ?? false;
              return FilterChip(
                label: Text(_getTypeLabel(type)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _params = _params.copyWith(
                        propertyTypes: [
                          ...(_params.propertyTypes ?? []),
                          type,
                        ],
                      );
                    } else {
                      _params = _params.copyWith(
                        propertyTypes: _params.propertyTypes
                            ?.where((t) => t != type)
                            .toList(),
                      );
                    }
                  });
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 16),
          
          // Prix
          Text(
            'Prix (FCFA)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Min',
                    border: OutlineInputBorder(
                      borderRadius: SwaTheme.borderRadius,
                    ),
                  ),
                  onChanged: (value) {
                    _params = _params.copyWith(
                      minPrice: double.tryParse(value),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Max',
                    border: OutlineInputBorder(
                      borderRadius: SwaTheme.borderRadius,
                    ),
                  ),
                  onChanged: (value) {
                    _params = _params.copyWith(
                      maxPrice: double.tryParse(value),
                    );
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Surface
          Text(
            'Surface (m²)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minAreaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Min',
                    border: OutlineInputBorder(
                      borderRadius: SwaTheme.borderRadius,
                    ),
                  ),
                  onChanged: (value) {
                    _params = _params.copyWith(
                      minArea: double.tryParse(value),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxAreaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Max',
                    border: OutlineInputBorder(
                      borderRadius: SwaTheme.borderRadius,
                    ),
                  ),
                  onChanged: (value) {
                    _params = _params.copyWith(
                      maxArea: double.tryParse(value),
                    );
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Chambres et salles de bain
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chambres',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _params.minBedrooms,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: SwaTheme.borderRadius,
                        ),
                      ),
                      items: List.generate(6, (index) {
                        return DropdownMenuItem(
                          value: index,
                          child: Text(index == 0 ? 'Tous' : '$index+'),
                        );
                      }),
                      onChanged: (value) {
                        _params = _params.copyWith(
                          minBedrooms: value,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Salles de bain',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _params.minBathrooms,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: SwaTheme.borderRadius,
                        ),
                      ),
                      items: List.generate(4, (index) {
                        return DropdownMenuItem(
                          value: index,
                          child: Text(index == 0 ? 'Tous' : '$index+'),
                        );
                      }),
                      onChanged: (value) {
                        _params = _params.copyWith(
                          minBathrooms: value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Bouton Appliquer
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Appliquer les filtres',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(PropertyType type) {
    switch (type) {
      case PropertyType.apartment:
        return 'Appartement';
      case PropertyType.house:
        return 'Maison';
      case PropertyType.villa:
        return 'Villa';
      case PropertyType.studio:
        return 'Studio';
      case PropertyType.commercial:
        return 'Commercial';
      case PropertyType.land:
        return 'Terrain';
    }
  }
}