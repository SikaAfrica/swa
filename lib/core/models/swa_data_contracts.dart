// 📁 core/models/swa_data_contracts.dart
// Contrats de données minimum pour la compatibilité entre SWA standalone et SIKA

/// Contrat minimum pour un produit SWA
abstract class SwaProductContract {
  /// ID unique du produit (obligatoire)
  String get id;
  
  /// Nom du produit (obligatoire)
  String get name;
  
  /// Prix du produit (obligatoire, >= 0)
  double get price;
  
  /// Type de produit (optionnel)
  String? get type;
  
  /// ID du vendeur (optionnel)
  String? get sellerId;
  
  /// Convertir en Map pour la synchronisation
  Map<String, dynamic> toSyncMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'type': type,
      'sellerId': sellerId,
    };
  }
}

/// Contrat minimum pour une commande de produit SWA
abstract class SwaProductOrderContract {
  /// ID unique de la commande (obligatoire)
  String get id;
  
  /// ID du client (obligatoire)
  String get customerId;
  
  /// Liste des items (obligatoire, non vide)
  List<Map<String, dynamic>> get items;
  
  /// Montant total (obligatoire, >= 0)
  double get total;
  
  /// Statut de la commande (obligatoire)
  String get status;
  
  /// Convertir en Map pour la synchronisation
  Map<String, dynamic> toSyncMap() {
    return {
      'id': id,
      'customerId': customerId,
      'items': items,
      'total': total,
      'status': status,
    };
  }
}

/// Contrat minimum pour une propriété SWA
abstract class SwaPropertyContract {
  /// ID unique de la propriété (obligatoire)
  String get id;
  
  /// Titre de la propriété (obligatoire)
  String get title;
  
  /// Prix de la propriété (obligatoire, >= 0)
  double get price;
  
  /// Localisation (obligatoire)
  Map<String, dynamic> get location;
  
  /// Type de propriété (optionnel)
  String? get type;
  
  /// Statut de la propriété (optionnel)
  String? get status;
  
  /// Convertir en Map pour la synchronisation
  Map<String, dynamic> toSyncMap() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'location': location,
      'type': type,
      'status': status,
    };
  }
}

/// Contrat minimum pour une conversation
abstract class SwaConversationContract {
  /// ID unique de la conversation (obligatoire)
  String get id;
  
  /// Titre de la conversation (obligatoire)
  String get title;
  
  /// Liste des participants (obligatoire, non vide)
  List<String> get participants;
  
  /// ID du contexte (optionnel, ex: propertyId, orderId)
  String? get contextId;
  
  /// Type de contexte (optionnel, ex: 'property', 'order')
  String? get contextType;
  
  /// Espace associé (obligatoire)
  String get space;
  
  /// Convertir en Map pour la synchronisation
  Map<String, dynamic> toSyncMap() {
    return {
      'id': id,
      'title': title,
      'participants': participants,
      'contextId': contextId,
      'contextType': contextType,
      'space': space,
    };
  }
}

/// Contrat minimum pour un message
abstract class SwaMessageContract {
  /// ID unique du message (obligatoire)
  String get id;
  
  /// ID de la conversation (obligatoire)
  String get conversationId;
  
  /// Contenu du message (obligatoire)
  String get content;
  
  /// Type de message (optionnel, défaut: 'text')
  String get type;
  
  /// Timestamp de création (obligatoire)
  DateTime get timestamp;
  
  /// Convertir en Map pour la synchronisation
  Map<String, dynamic> toSyncMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'content': content,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Helper pour valider qu'un objet respecte un contrat
class SwaContractValidator {
  /// Valider qu'un Map respecte le contrat produit minimum
  static bool validateProductContract(Map<String, dynamic> data) {
    return data.containsKey('id') &&
           data.containsKey('name') &&
           data.containsKey('price') &&
           data['id'] != null &&
           data['name'] != null &&
           data['price'] != null &&
           (data['price'] as num) >= 0;
  }
  
  /// Valider qu'un Map respecte le contrat commande produit minimum
  static bool validateProductOrderContract(Map<String, dynamic> data) {
    return data.containsKey('id') &&
           data.containsKey('customerId') &&
           data.containsKey('items') &&
           data.containsKey('total') &&
           data['id'] != null &&
           data['customerId'] != null &&
           (data['items'] as List).isNotEmpty &&
           data['total'] != null &&
           (data['total'] as num) >= 0;
  }
  
  /// Valider qu'un Map respecte le contrat propriété minimum
  static bool validatePropertyContract(Map<String, dynamic> data) {
    return data.containsKey('id') &&
           data.containsKey('title') &&
           data.containsKey('price') &&
           data.containsKey('location') &&
           data['id'] != null &&
           data['title'] != null &&
           data['price'] != null &&
           (data['price'] as num) >= 0 &&
           data['location'] != null;
  }
  
  /// Valider qu'un Map respecte le contrat conversation minimum
  static bool validateConversationContract(Map<String, dynamic> data) {
    return data.containsKey('id') &&
           data.containsKey('title') &&
           data.containsKey('participants') &&
           data['id'] != null &&
           data['title'] != null &&
           (data['participants'] as List).isNotEmpty;
  }
  
  /// Valider qu'un Map respecte le contrat message minimum
  static bool validateMessageContract(Map<String, dynamic> data) {
    return data.containsKey('id') &&
           data.containsKey('conversationId') &&
           data.containsKey('content') &&
           data['id'] != null &&
           data['conversationId'] != null &&
           data['content'] != null;
  }
}

