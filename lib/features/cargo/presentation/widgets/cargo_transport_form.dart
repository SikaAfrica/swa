import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';

/// Widget pour le formulaire de création de transport de marchandises
class CargoTransportForm extends StatefulWidget {
  final Function({
    required String pickupAddress,
    required String deliveryAddress,
    required String cargoType,
    required String description,
    double weight,
    double volume,
    String priority,
    String? specialInstructions,
    double estimatedValue,
  }) onSubmit;

  const CargoTransportForm({
    super.key,
    required this.onSubmit,
  });

  @override
  State<CargoTransportForm> createState() => _CargoTransportFormState();
}

class _CargoTransportFormState extends State<CargoTransportForm> {
  final _formKey = GlobalKey<FormState>();
  final _pickupAddressController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _weightController = TextEditingController();
  final _volumeController = TextEditingController();
  final _valueController = TextEditingController();
  
  String _selectedCargoType = 'furniture';
  String _selectedPriority = 'normal';
  bool _isLoading = false;

  final List<Map<String, String>> _cargoTypes = [
    {'value': 'furniture', 'label': 'Meubles', 'icon': 'chair'},
    {'value': 'materials', 'label': 'Matériaux', 'icon': 'construction'},
    {'value': 'equipment', 'label': 'Équipements', 'icon': 'hardware'},
    {'value': 'appliances', 'label': 'Électroménager', 'icon': 'kitchen'},
    {'value': 'fixtures', 'label': 'Fixtures', 'icon': 'lightbulb'},
    {'value': 'tools', 'label': 'Outils', 'icon': 'build'},
    {'value': 'supplies', 'label': 'Fournitures', 'icon': 'inventory'},
    {'value': 'decoration', 'label': 'Décoration', 'icon': 'palette'},
    {'value': 'other', 'label': 'Autre', 'icon': 'category'},
  ];

  final List<Map<String, String>> _priorityLevels = [
    {'value': 'normal', 'label': 'Normal', 'description': 'Livraison standard'},
    {'value': 'urgent', 'label': 'Urgent', 'description': 'Livraison prioritaire'},
    {'value': 'express', 'label': 'Express', 'description': 'Livraison rapide'},
    {'value': 'economy', 'label': 'Économique', 'description': 'Livraison économique'},
  ];

  @override
  void dispose() {
    _pickupAddressController.dispose();
    _deliveryAddressController.dispose();
    _descriptionController.dispose();
    _instructionsController.dispose();
    _weightController.dispose();
    _volumeController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.onSubmit(
        pickupAddress: _pickupAddressController.text.trim(),
        deliveryAddress: _deliveryAddressController.text.trim(),
        cargoType: _selectedCargoType,
        description: _descriptionController.text.trim(),
        weight: double.tryParse(_weightController.text) ?? 0.0,
        volume: double.tryParse(_volumeController.text) ?? 0.0,
        priority: _selectedPriority,
        specialInstructions: _instructionsController.text.trim().isEmpty 
            ? null 
            : _instructionsController.text.trim(),
        estimatedValue: double.tryParse(_valueController.text) ?? 0.0,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: SwaTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: SwaTheme.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // En-tête
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Indicateur de drag
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: SwaTheme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Titre
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping,
                        color: SwaTheme.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Nouveau transport LOTO Cargo',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: SwaTheme.textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Formulaire
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type de marchandise
                      Text(
                        'Type de marchandise',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sélectionnez le type de marchandise à transporter',
                        style: TextStyle(
                          fontSize: 14,
                          color: SwaTheme.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Grille de types de marchandise
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.2,
                        children: _cargoTypes.map((type) {
                          final isSelected = _selectedCargoType == type['value'];
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedCargoType = type['value']!;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? SwaTheme.primaryColor.withOpacity(0.1)
                                    : SwaTheme.backgroundColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected 
                                      ? SwaTheme.primaryColor
                                      : SwaTheme.dividerColor,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getCargoTypeIcon(type['icon']!),
                                    color: isSelected 
                                        ? SwaTheme.primaryColor
                                        : SwaTheme.textSecondaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    type['label']!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected 
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: isSelected 
                                          ? SwaTheme.primaryColor
                                          : SwaTheme.textColor,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Description
                      Text(
                        'Description de la marchandise',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          hintText: 'Décrivez la marchandise à transporter...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez décrire la marchandise';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Caractéristiques
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Poids (kg)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: SwaTheme.textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: _weightController,
                                  decoration: InputDecoration(
                                    hintText: '0.0',
                                    prefixIcon: const Icon(Icons.fitness_center_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Volume (m³)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: SwaTheme.textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextFormField(
                                  controller: _volumeController,
                                  decoration: InputDecoration(
                                    hintText: '0.0',
                                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Valeur estimée
                      Text(
                        'Valeur estimée (FCFA)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _valueController,
                        decoration: InputDecoration(
                          hintText: '0',
                          prefixIcon: const Icon(Icons.monetization_on_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Priorité
                      Text(
                        'Priorité de transport',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._priorityLevels.map((priority) {
                        final isSelected = _selectedPriority == priority['value'];
                        return RadioListTile<String>(
                          value: priority['value']!,
                          groupValue: _selectedPriority,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedPriority = value;
                              });
                            }
                          },
                          title: Text(
                            priority['label']!,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              color: isSelected ? SwaTheme.primaryColor : SwaTheme.textColor,
                            ),
                          ),
                          subtitle: Text(
                            priority['description']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: SwaTheme.textSecondaryColor,
                            ),
                          ),
                          activeColor: SwaTheme.primaryColor,
                        );
                      }).toList(),
                      
                      const SizedBox(height: 16),
                      
                      // Adresses
                      Text(
                        'Adresses de transport',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      TextFormField(
                        controller: _pickupAddressController,
                        decoration: InputDecoration(
                          labelText: 'Adresse de retrait',
                          hintText: 'Ex: Fournisseur, Zone Industrielle',
                          prefixIcon: const Icon(Icons.location_on_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez entrer une adresse de retrait';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 12),
                      
                      TextFormField(
                        controller: _deliveryAddressController,
                        decoration: InputDecoration(
                          labelText: 'Adresse de livraison',
                          hintText: 'Ex: Propriété, Marcory',
                          prefixIcon: const Icon(Icons.location_on),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez entrer une adresse de livraison';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Instructions (optionnel)
                      Text(
                        'Instructions spéciales (optionnel)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _instructionsController,
                        decoration: InputDecoration(
                          hintText: 'Instructions spéciales pour le transport...',
                          prefixIcon: const Icon(Icons.note_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        maxLines: 2,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Informations supplémentaires
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: SwaTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: SwaTheme.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: SwaTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Le transport sera confirmé après validation par nos services.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: SwaTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Bouton de soumission
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SwaTheme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Créer le transport',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCargoTypeIcon(String iconName) {
    switch (iconName) {
      case 'chair':
        return Icons.chair;
      case 'construction':
        return Icons.construction;
      case 'hardware':
        return Icons.hardware;
      case 'kitchen':
        return Icons.kitchen;
      case 'lightbulb':
        return Icons.lightbulb;
      case 'build':
        return Icons.build;
      case 'inventory':
        return Icons.inventory;
      case 'palette':
        return Icons.palette;
      case 'category':
        return Icons.category;
      default:
        return Icons.local_shipping;
    }
  }
}
