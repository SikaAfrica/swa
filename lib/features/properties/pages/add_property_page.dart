// Page d'ajout/modification de propriété SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/services/swa_api_service.dart';
import '../../../core/providers/idjowle_djassi_providers.dart';

class AddPropertyPage extends ConsumerStatefulWidget {
  final String? propertyId; // null pour ajout, non-null pour modification
  
  const AddPropertyPage({
    super.key,
    this.propertyId,
  });

  @override
  ConsumerState<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends ConsumerState<AddPropertyPage> {
  final SwaApiService _apiService = SwaApiService();
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs de formulaire
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _areaController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  
  // Variables d'état
  PropertyType _selectedType = PropertyType.apartment;
  PropertyStatus _selectedStatus = PropertyStatus.forSale;
  PropertyTransaction _selectedTransaction = PropertyTransaction.sale;
  String _currency = 'FCFA';
  bool _isPromoted = false;
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.propertyId != null;
    if (_isEditMode) {
      _loadProperty();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _neighborhoodController.dispose();
    super.dispose();
  }

  Future<void> _loadProperty() async {
    if (widget.propertyId == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final response = await _apiService.getProperty(widget.propertyId!);
      if (response.success && response.data != null) {
        final property = response.data!;
        _populateForm(property);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: $e'),
          backgroundColor: SwaTheme.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateForm(Property property) {
    _titleController.text = property.title;
    _descriptionController.text = property.description;
    _priceController.text = property.price.toString();
    _areaController.text = property.area.toString();
    _bedroomsController.text = property.bedrooms.toString();
    _bathroomsController.text = property.bathrooms.toString();
    _addressController.text = property.location.address;
    _cityController.text = property.location.city;
    _neighborhoodController.text = property.location.zone ?? '';
    
    setState(() {
      _selectedType = property.type;
      _selectedStatus = property.status;
      _selectedTransaction = property.transaction;
      _currency = property.currency;
      _isPromoted = property.isPromoted;
    });
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final property = Property(
        id: widget.propertyId ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        status: _selectedStatus,
        transaction: _selectedTransaction,
        price: double.parse(_priceController.text),
        currency: _currency,
        area: double.parse(_areaController.text),
        bedrooms: int.parse(_bedroomsController.text),
        bathrooms: int.parse(_bathroomsController.text),
        location: Location(
          address: _addressController.text.trim(),
          city: _cityController.text.trim(),
          country: 'Côte d\'Ivoire',
          zone: _neighborhoodController.text.trim().isEmpty
              ? null
              : _neighborhoodController.text.trim(),
        ),
        images: [], // TODO: Implémenter l'upload d'images
        videos: const [],
        features: [], // TODO: Implémenter la sélection de caractéristiques
        isAvailable: true,
        isPromoted: _isPromoted,
        ownerId: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Récupérer les services IDJOWLÊ et DJASSI
      final idjowleSync = ref.read(idjowleSyncServiceProvider);
      final djassiSync = ref.read(djassiSyncServiceProvider);

      ApiResponse response;
      if (_isEditMode) {
        response = await _apiService.updateProperty(widget.propertyId!, property);
      } else {
        response = await _apiService.createProperty(
          property,
          idjowleSync: idjowleSync,
          djassiSync: djassiSync,
        );
      }

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? 'Propriété mise à jour' : 'Propriété créée',
            ),
            backgroundColor: SwaTheme.success,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: SwaTheme.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: SwaTheme.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: Text(_isEditMode ? 'Modifier la propriété' : 'Ajouter une propriété'),
        backgroundColor: SwaTheme.surface,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _saveProperty,
              child: const Text('Enregistrer'),
            ),
        ],
      ),
      body: _isLoading && !_isEditMode
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: SwaTheme.paddingMedium,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfoSection(),
                    const SizedBox(height: 24),
                    _buildPropertyDetailsSection(),
                    const SizedBox(height: 24),
                    _buildLocationSection(),
                    const SizedBox(height: 24),
                    _buildSettingsSection(),
                    const SizedBox(height: 100), // Espace pour le bouton flottant
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _saveProperty,
        icon: _isLoading 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Icon(_isEditMode ? Icons.save : Icons.add),
        label: Text(_isEditMode ? 'Enregistrer' : 'Créer'),
        backgroundColor: SwaTheme.primary,
      ),
    );
  }

  Widget _buildBasicInfoSection() {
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
          Text(
            'Informations de base',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Titre
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Titre de la propriété',
              hintText: 'Ex: Appartement 3 chambres à Cocody',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Le titre est requis';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // Description
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Décrivez la propriété...',
            ),
            maxLines: 3,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'La description est requise';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // Type de propriété
          DropdownButtonFormField<PropertyType>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Type de propriété',
            ),
            items: PropertyType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedType = value!;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyDetailsSection() {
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
          Text(
            'Détails de la propriété',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Prix et devise
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Prix',
                    hintText: '50000000',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le prix est requis';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Prix invalide';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _currency,
                  decoration: const InputDecoration(
                    labelText: 'Devise',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'FCFA', child: Text('FCFA')),
                    DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _currency = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Surface et chambres
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _areaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface (m²)',
                    hintText: '120',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Surface requise';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Surface invalide';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _bedroomsController,
                  decoration: const InputDecoration(
                    labelText: 'Chambres',
                    hintText: '3',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nombre de chambres requis';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Nombre invalide';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _bathroomsController,
                  decoration: const InputDecoration(
                    labelText: 'Salles de bain',
                    hintText: '2',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nombre de salles de bain requis';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Nombre invalide';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Statut et transaction
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<PropertyStatus>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Statut',
                  ),
                  items: PropertyStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<PropertyTransaction>(
                  value: _selectedTransaction,
                  decoration: const InputDecoration(
                    labelText: 'Transaction',
                  ),
                  items: PropertyTransaction.values.map((transaction) {
                    return DropdownMenuItem(
                      value: transaction,
                      child: Text(transaction.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedTransaction = value!;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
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
          Text(
            'Localisation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Adresse',
              hintText: 'Ex: Rue des Jardins, Cocody',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'L\'adresse est requise';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _neighborhoodController,
                  decoration: const InputDecoration(
                    labelText: 'Quartier',
                    hintText: 'Cocody',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le quartier est requis';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    hintText: 'Abidjan',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'La ville est requise';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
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
          Text(
            'Paramètres',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          SwitchListTile(
            title: const Text('Propriété en vedette'),
            subtitle: const Text('Mettre en avant cette propriété'),
            value: _isPromoted,
            onChanged: (value) {
              setState(() {
                _isPromoted = value;
              });
            },
            activeColor: SwaTheme.primary,
          ),
        ],
      ),
    );
  }
}
