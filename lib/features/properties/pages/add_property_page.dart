// Page d'ajout/modification de propriété SWA
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/services/swa_api_service.dart';
import '../../../core/services/auth_token_coordinator.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/swa_providers.dart';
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
  static const String _lastTemplateKey = 'swa_last_property_template';

  final SwaApiService _apiService = SwaApiService()..initialize();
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

  // Images
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile> _selectedImages = [];
  List<Uint8List> _selectedImageBytes = [];

  // Caractéristiques
  final List<String> _availableFeatures = [
    'Piscine',
    'Garage',
    'Jardin',
    'Climatisation',
    'Terrasse',
    'Balcon',
    'Ascenseur',
    'Gardiennage',
    'Sécurité',
    'Vue mer',
    'Meublé',
    'Cuisine équipée',
    'Cheminée',
    'Parking',
    'Interphone',
    'Digicode',
  ];
  final Set<String> _selectedFeatures = {};

  @override
  void initState() {
    super.initState();
    _apiService.initialize();
    _isEditMode = widget.propertyId != null;
    if (_isEditMode) {
      _loadProperty();
    } else {
      _loadLastTemplate();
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

  Future<void> _loadLastTemplate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_lastTemplateKey);
      if (jsonString == null || jsonString.isEmpty) return;

      final data = json.decode(jsonString) as Map<String, dynamic>;
      _titleController.text = (data['title'] ?? '').toString();
      _descriptionController.text = (data['description'] ?? '').toString();
      _priceController.text = (data['price'] ?? '').toString();
      _areaController.text = (data['area'] ?? '').toString();
      _bedroomsController.text = (data['bedrooms'] ?? '').toString();
      _bathroomsController.text = (data['bathrooms'] ?? '').toString();
      _addressController.text = (data['address'] ?? '').toString();
      _cityController.text = (data['city'] ?? '').toString();
      _neighborhoodController.text = (data['zone'] ?? '').toString();

      setState(() {
        _currency = (data['currency'] ?? 'FCFA').toString();
        _isPromoted = data['isPromoted'] == true;
        _selectedType = PropertyType.values.firstWhere(
          (e) => e.name == data['type'],
          orElse: () => PropertyType.apartment,
        );
        _selectedStatus = PropertyStatus.values.firstWhere(
          (e) => e.name == data['status'],
          orElse: () => PropertyStatus.forSale,
        );
        _selectedTransaction = PropertyTransaction.values.firstWhere(
          (e) => e.name == data['transaction'],
          orElse: () => PropertyTransaction.sale,
        );
      });
    } catch (e) {
      print('[Property] Erreur chargement dernier template: $e');
    }
  }

  Future<void> _saveLastTemplate(Property property) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'title': property.title,
        'description': property.description,
        'price': property.price,
        'currency': property.currency,
        'area': property.area,
        'bedrooms': property.bedrooms,
        'bathrooms': property.bathrooms,
        'address': property.location.address,
        'city': property.location.city,
        'zone': property.location.zone,
        'type': property.type.name,
        'status': property.status.name,
        'transaction': property.transaction.name,
        'isPromoted': property.isPromoted,
      };
      await prefs.setString(_lastTemplateKey, json.encode(data));
    } catch (e) {
      print('[Property] Erreur sauvegarde dernier template: $e');
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        final List<Uint8List> bytesList = [];
        for (final image in images) {
          final bytes = await image.readAsBytes();
          bytesList.add(bytes);
        }
        setState(() {
          _selectedImages.addAll(images);
          _selectedImageBytes.addAll(bytesList);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sélection: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  MediaType _mimeFromFilename(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    const map = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg',
      'png': 'image/png', 'webp': 'image/webp',
      'gif': 'image/gif', 'bmp': 'image/bmp',
    };
    final mime = map[ext] ?? 'image/jpeg';
    final parts = mime.split('/');
    return MediaType(parts[0], parts[1]);
  }

  Future<String?> _uploadSingleImage(Uint8List bytes, String filename) async {
    final token = await AuthTokenCoordinator.ensureFreshAccessToken();
    final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/upload');
    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(http.MultipartFile.fromBytes(
      'file', bytes,
      filename: filename,
      contentType: _mimeFromFilename(filename),
    ));
    print('[Property] Upload → $uri file=$filename');
    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    print('[Property] Upload status=${streamed.statusCode} body=$body');
    if (streamed.statusCode == 200) {
      final data = json.decode(body) as Map<String, dynamic>;
      return data['media_url'] as String?;
    }
    throw Exception('Upload échoué (${streamed.statusCode}): $body');
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      _selectedImageBytes.removeAt(index);
    });
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      // S'assurer que le service API a un token frais
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      _apiService.initialize(authToken: token);

      // 1. Upload des images
      final List<String> imageUrls = [];
      for (int i = 0; i < _selectedImages.length; i++) {
        final url = await _uploadSingleImage(_selectedImageBytes[i], _selectedImages[i].name);
        if (url != null) imageUrls.add(url);
      }
      print('[Property] Images uploadées: $imageUrls');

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
        images: imageUrls,
        videos: const [],
        features: _selectedFeatures.toList(),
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
        final agentId = ref.read(authStateProvider).user?.id ?? '';
        response = await _apiService.createProperty(
          property,
          agentId: agentId,
          idjowleSync: idjowleSync,
          djassiSync: djassiSync,
        );
      }

      if (response.success) {
        if (!_isEditMode) {
          await _saveLastTemplate(property);
        }
        ref.invalidate(swaPropertiesProvider);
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
      ),
      body: _isLoading && !_isEditMode
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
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
                    _buildFeaturesSection(),
                    const SizedBox(height: 24),
                    _buildImageSection(),
                    const SizedBox(height: 24),
                    _buildSettingsSection(),
                    const SizedBox(height: 24),
                    _buildSubmitButton(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Container(
      padding: const EdgeInsets.all(12),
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
      padding: const EdgeInsets.all(12),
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
      padding: const EdgeInsets.all(12),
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

  Widget _buildFeaturesSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Caractéristiques',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableFeatures.map((feature) {
              final isSelected = _selectedFeatures.contains(feature);
              return FilterChip(
                label: Text(feature),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedFeatures.add(feature);
                    } else {
                      _selectedFeatures.remove(feature);
                    }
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
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(12),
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

  Widget _buildImageSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickImages,
          child: Center(
            child: Icon(
              Icons.add_a_photo,
              size: 48,
              color: SwaTheme.primary,
            ),
          ),
        ),
        if (_selectedImages.isNotEmpty)
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _selectedImageBytes[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: SwaTheme.surfaceVariant,
                              child: Icon(Icons.broken_image, color: SwaTheme.textSecondary),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 12,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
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
            : Icon(_isEditMode ? Icons.save : Icons.add_home_work),
        label: Text(_isEditMode ? 'Enregistrer' : 'Ajouter le bien'),
        style: ElevatedButton.styleFrom(
          backgroundColor: SwaTheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
