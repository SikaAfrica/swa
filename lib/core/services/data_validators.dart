// 📁 core/services/data_validators.dart
// Validateurs pour les données SWA avant synchronisation

/// Exception de validation
class ValidationException implements Exception {
  final String message;
  final String? field;
  
  ValidationException(this.message, [this.field]);
  
  @override
  String toString() => field != null 
    ? 'ValidationException [$field]: $message'
    : 'ValidationException: $message';
}

/// Validateur de données pour la synchronisation SWA
class SwaDataValidator {
  /// Valider les données selon le type
  static Map<String, dynamic>? validateData(
    String dataType,
    Map<String, dynamic> data,
  ) {
    try {
      switch (dataType) {
        case 'product':
          return _validateProduct(data);
        case 'product_order':
          return _validateProductOrder(data);
        case 'property':
          return _validateProperty(data);
        case 'conversation':
          return _validateConversation(data);
        case 'message':
          return _validateMessage(data);
        default:
          // Pour les types non spécifiés, validation basique
          return _validateBasic(data);
      }
    } catch (e) {
      throw ValidationException('Erreur de validation: $e');
    }
  }
  
  /// Validation basique (champs obligatoires communs)
  static Map<String, dynamic>? _validateBasic(Map<String, dynamic> data) {
    // Validation minimale : au moins un champ
    if (data.isEmpty) {
      throw ValidationException('Les données ne peuvent pas être vides');
    }
    return data;
  }
  
  /// Valider un produit
  static Map<String, dynamic>? _validateProduct(Map<String, dynamic> data) {
    final errors = <String>[];
    
    if (data['id'] == null || data['id'].toString().isEmpty) {
      errors.add('id est obligatoire');
    }
    
    if (data['name'] == null || data['name'].toString().isEmpty) {
      errors.add('name est obligatoire');
    }
    
    if (data['price'] == null) {
      errors.add('price est obligatoire');
    } else {
      final price = data['price'];
      if (price is! num || price < 0) {
        errors.add('price doit être un nombre positif');
      }
    }
    
    if (errors.isNotEmpty) {
      throw ValidationException(
        'Produit invalide: ${errors.join(", ")}',
        'product',
      );
    }
    
    return data;
  }
  
  /// Valider une commande de produit
  static Map<String, dynamic>? _validateProductOrder(Map<String, dynamic> data) {
    final errors = <String>[];
    
    if (data['id'] == null || data['id'].toString().isEmpty) {
      errors.add('id est obligatoire');
    }
    
    if (data['customerId'] == null || data['customerId'].toString().isEmpty) {
      errors.add('customerId est obligatoire');
    }
    
    if (data['items'] == null || (data['items'] as List).isEmpty) {
      errors.add('items ne peut pas être vide');
    }
    
    if (data['total'] == null) {
      errors.add('total est obligatoire');
    } else {
      final total = data['total'];
      if (total is! num || total < 0) {
        errors.add('total doit être un nombre positif');
      }
    }
    
    if (errors.isNotEmpty) {
      throw ValidationException(
        'Commande produit invalide: ${errors.join(", ")}',
        'product_order',
      );
    }
    
    return data;
  }
  
  /// Valider une propriété
  static Map<String, dynamic>? _validateProperty(Map<String, dynamic> data) {
    final errors = <String>[];
    
    if (data['id'] == null || data['id'].toString().isEmpty) {
      errors.add('id est obligatoire');
    }
    
    if (data['title'] == null || data['title'].toString().isEmpty) {
      errors.add('title est obligatoire');
    }
    
    if (data['price'] == null) {
      errors.add('price est obligatoire');
    } else {
      final price = data['price'];
      if (price is! num || price < 0) {
        errors.add('price doit être un nombre positif');
      }
    }
    
    if (data['location'] == null) {
      errors.add('location est obligatoire');
    }
    
    if (errors.isNotEmpty) {
      throw ValidationException(
        'Propriété invalide: ${errors.join(", ")}',
        'property',
      );
    }
    
    return data;
  }
  
  /// Valider une conversation
  static Map<String, dynamic>? _validateConversation(Map<String, dynamic> data) {
    final errors = <String>[];
    
    if (data['title'] == null || data['title'].toString().isEmpty) {
      errors.add('title est obligatoire');
    }
    
    if (data['participants'] == null || (data['participants'] as List).isEmpty) {
      errors.add('participants ne peut pas être vide');
    }
    
    if (errors.isNotEmpty) {
      throw ValidationException(
        'Conversation invalide: ${errors.join(", ")}',
        'conversation',
      );
    }
    
    return data;
  }
  
  /// Valider un message
  static Map<String, dynamic>? _validateMessage(Map<String, dynamic> data) {
    final errors = <String>[];
    
    if (data['conversationId'] == null || data['conversationId'].toString().isEmpty) {
      errors.add('conversationId est obligatoire');
    }
    
    if (data['content'] == null || data['content'].toString().isEmpty) {
      errors.add('content est obligatoire');
    }
    
    if (errors.isNotEmpty) {
      throw ValidationException(
        'Message invalide: ${errors.join(", ")}',
        'message',
      );
    }
    
    return data;
  }
}

