import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';

/// Widget pour le formulaire de création de livraison
class DeliveryForm extends StatefulWidget {
  final Function({
    required String pickupAddress,
    required String deliveryAddress,
    required String deliveryType,
    String? deliveryInstructions,
  }) onSubmit;

  const DeliveryForm({
    super.key,
    required this.onSubmit,
  });

  @override
  State<DeliveryForm> createState() => _DeliveryFormState();
}

class _DeliveryFormState extends State<DeliveryForm> {
  final _formKey = GlobalKey<FormState>();
  final _pickupAddressController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  String _selectedDeliveryType = 'documents';
  bool _isLoading = false;

  final List<Map<String, String>> _deliveryTypes = [
    {'value': 'documents', 'label': 'Documents', 'icon': 'description'},
    {'value': 'keys', 'label': 'Clés', 'icon': 'vpn_key'},
    {'value': 'materials', 'label': 'Matériaux', 'icon': 'construction'},
    {'value': 'samples', 'label': 'Échantillons', 'icon': 'science'},
    {'value': 'signage', 'label': 'Panneaux', 'icon': 'signpost'},
    {'value': 'small_items', 'label': 'Petits objets', 'icon': 'category'},
  ];

  @override
  void dispose() {
    _pickupAddressController.dispose();
    _deliveryAddressController.dispose();
    _instructionsController.dispose();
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
        deliveryType: _selectedDeliveryType,
        deliveryInstructions: _instructionsController.text.trim().isEmpty 
            ? null 
            : _instructionsController.text.trim(),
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
                      Text(
                        'Nouvelle livraison MOTO',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const Spacer(),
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
                      // Type de livraison
                      Text(
                        'Type de livraison',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sélectionnez le type d\'objet à livrer',
                        style: TextStyle(
                          fontSize: 14,
                          color: SwaTheme.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Grille de types de livraison
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.2,
                        children: _deliveryTypes.map((type) {
                          final isSelected = _selectedDeliveryType == type['value'];
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedDeliveryType = type['value']!;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? SwaTheme.primaryColor.withOpacity(0.1)
                                    : SwaTheme.backgroundColor,
                                borderRadius: BorderRadius.circular(12),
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
                                    _getDeliveryTypeIcon(type['icon']!),
                                    color: isSelected 
                                        ? SwaTheme.primaryColor
                                        : SwaTheme.textSecondaryColor,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    type['label']!,
                                    style: TextStyle(
                                      fontSize: 12,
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
                      
                      const SizedBox(height: 24),
                      
                      // Adresse de retrait
                      Text(
                        'Adresse de retrait',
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
                          hintText: 'Ex: Agence immobilière, Plateau',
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
                      
                      const SizedBox(height: 16),
                      
                      // Adresse de livraison
                      Text(
                        'Adresse de livraison',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _deliveryAddressController,
                        decoration: InputDecoration(
                          hintText: 'Ex: Client, Cocody',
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
                        'Instructions de livraison (optionnel)',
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
                          hintText: 'Instructions spéciales pour le livreur...',
                          prefixIcon: const Icon(Icons.note_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        maxLines: 3,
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
                                'La livraison sera confirmée après validation par nos services.',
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
                                  'Créer la livraison',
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

  IconData _getDeliveryTypeIcon(String iconName) {
    switch (iconName) {
      case 'description':
        return Icons.description;
      case 'vpn_key':
        return Icons.vpn_key;
      case 'construction':
        return Icons.construction;
      case 'science':
        return Icons.science;
      case 'signpost':
        return Icons.signpost;
      case 'category':
        return Icons.category;
      default:
        return Icons.local_shipping;
    }
  }
}
