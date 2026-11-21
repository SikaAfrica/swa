// Modal de filtres pour les propriétés SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';

class PropertyFiltersModal extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final Function(Map<String, dynamic>) onApply;

  const PropertyFiltersModal({
    super.key,
    required this.currentFilters,
    required this.onApply,
  });

  @override
  State<PropertyFiltersModal> createState() => _PropertyFiltersModalState();
}

class _PropertyFiltersModalState extends State<PropertyFiltersModal> {
  late double _minPrice;
  late double _maxPrice;
  String? _propertyType;
  int? _minBedrooms;
  int? _maxBedrooms;
  String? _location;

  final List<String> _propertyTypes = [
    'Appartement',
    'Villa',
    'Maison',
    'Terrain',
    'Bureau',
    'Commerce',
  ];

  @override
  void initState() {
    super.initState();
    _minPrice = widget.currentFilters['minPrice'] ?? 0;
    _maxPrice = widget.currentFilters['maxPrice'] ?? 100000000;
    _propertyType = widget.currentFilters['propertyType'];
    _minBedrooms = widget.currentFilters['minBedrooms'];
    _maxBedrooms = widget.currentFilters['maxBedrooms'];
    _location = widget.currentFilters['location'];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: SwaTheme.border)),
            ),
            child: Row(
              children: [
                const Text(
                  'Filtres',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text(
                    'Réinitialiser',
                    style: TextStyle(color: SwaTheme.primary),
                  ),
                ),
              ],
            ),
          ),
          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prix
                _buildSectionTitle('Prix (XOF)'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildPriceField('Min', _minPrice, (value) {
                        setState(() => _minPrice = value);
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildPriceField('Max', _maxPrice, (value) {
                        setState(() => _maxPrice = value);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Type de propriété
                _buildSectionTitle('Type de propriété'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _propertyTypes.map((type) {
                    final isSelected = _propertyType == type;
                    return FilterChip(
                      label: Text(type),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _propertyType = selected ? type : null;
                        });
                      },
                      selectedColor: SwaTheme.primary.withOpacity(0.2),
                      checkmarkColor: SwaTheme.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? SwaTheme.primary : SwaTheme.textPrimary,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                // Chambres
                _buildSectionTitle('Nombre de chambres'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildBedroomField('Min', _minBedrooms, (value) {
                        setState(() => _minBedrooms = value);
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildBedroomField('Max', _maxBedrooms, (value) {
                        setState(() => _maxBedrooms = value);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Localisation
                _buildSectionTitle('Localisation'),
                const SizedBox(height: 12),
                TextField(
                  controller: TextEditingController(text: _location ?? ''),
                  decoration: InputDecoration(
                    hintText: 'Ville, quartier...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: SwaTheme.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _location = value);
                  },
                ),
              ],
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: SwaTheme.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SwaTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Appliquer'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPriceField(String label, double value, Function(double) onChanged) {
    return TextField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: SwaTheme.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      onChanged: (value) {
        final parsed = double.tryParse(value);
        if (parsed != null) {
          onChanged(parsed);
        }
      },
      controller: TextEditingController(text: value.toInt().toString()),
    );
  }

  Widget _buildBedroomField(String label, int? value, Function(int?) onChanged) {
    return TextField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: SwaTheme.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      onChanged: (value) {
        final parsed = int.tryParse(value);
        onChanged(parsed);
      },
      controller: TextEditingController(text: value?.toString() ?? ''),
    );
  }

  void _resetFilters() {
    setState(() {
      _minPrice = 0;
      _maxPrice = 100000000;
      _propertyType = null;
      _minBedrooms = null;
      _maxBedrooms = null;
      _location = null;
    });
  }

  void _applyFilters() {
    final filters = {
      'minPrice': _minPrice,
      'maxPrice': _maxPrice,
      'propertyType': _propertyType,
      'minBedrooms': _minBedrooms,
      'maxBedrooms': _maxBedrooms,
      'location': _location,
    };
    widget.onApply(filters);
    Navigator.pop(context);
  }
}

// Fonction helper pour afficher le modal
void showPropertyFiltersModal(
  BuildContext context,
  Map<String, dynamic> currentFilters,
  Function(Map<String, dynamic>) onApply,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PropertyFiltersModal(
      currentFilters: currentFilters,
      onApply: onApply,
    ),
  );
}
