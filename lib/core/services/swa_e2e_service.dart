import 'message_encryption_service.dart';

/// Service E2E pour SWA
/// Gère le chiffrement/déchiffrement des messages sensibles dans SWA
class SwaE2EService {
  static final SwaE2EService _instance = SwaE2EService._internal();
  
  factory SwaE2EService() => _instance;
  
  SwaE2EService._internal();
  
  final MessageEncryptionService _encryptionService = MessageEncryptionService();
  
  bool _initialized = false;
  
  /// Initialiser le service E2E pour SWA
  Future<void> initialize({
    required String apiBaseUrl,
    required String authToken,
    required String userId,
  }) async {
    if (_initialized) return;

    await _encryptionService.initialize(
      apiBaseUrl: apiBaseUrl,
      authToken: authToken,
    );

    // X3DH est déjà initialisé dans initialize()
    // Publier les prekeys (DÉSACTIVÉ)
    // await _encryptionService.publishMyPrekeys();

    _initialized = true;
  }
  
  /// Chiffrer un message pour une conversation SWA
  Future<Map<String, dynamic>> encryptMessage({
    required String plaintext,
    required String recipientUserId,
    required String conversationId,
    String? senderUserId,
  }) async {
    if (!_initialized) {
      throw Exception('SwaE2EService not initialized');
    }
    
    return await _encryptionService.encryptMessage(
      plaintext,
      recipientUserId: recipientUserId,
      conversationId: conversationId,
      senderUserId: senderUserId,
    );
  }
  
  /// Envoyer un message chiffré
  Future<Map<String, dynamic>> sendEncryptedMessage({
    required String plaintext,
    required String recipientUserId,
    required String conversationId,
    String? senderUserId,
  }) async {
    if (!_initialized) {
      throw Exception('SwaE2EService not initialized');
    }

    return await _encryptionService.encryptAndSendMessage(
      plaintext,
      recipientUserId: recipientUserId,
      conversationId: conversationId,
      senderUserId: senderUserId,
    );
  }

  /// Déchiffrer un message reçu
  Future<String> decryptMessage({
    required Map<String, dynamic> encryptedMessage,
    required String senderUserId,
    required String recipientUserId,
  }) async {
    if (!_initialized) {
      throw Exception('SwaE2EService not initialized');
    }

    final result = await _encryptionService.decryptMessageFull(
      encryptedMessage: encryptedMessage,
      senderUserId: senderUserId,
      recipientUserId: recipientUserId,
    );

    return result['message'] as String? ?? encryptedMessage.toString();
  }
  
  /// Générer un ID de conversation pour SWA
  String generateConversationId({
    required String entityType, // 'property', 'contract', 'visit'
    required String entityId,
  }) {
    return 'swa_${entityType}_$entityId';
  }
  
  /// Obtenir la clé publique de l'utilisateur
  Future<String> getMyPublicKey() async {
    if (!_initialized) {
      throw Exception('SwaE2EService not initialized');
    }
    
    return await _encryptionService.getMyPublicKeyFromStorage();
  }
  
  /// Obtenir l'empreinte de la clé publique
  Future<String> getMyPublicKeyFingerprint() async {
    if (!_initialized) {
      throw Exception('SwaE2EService not initialized');
    }
    
    final publicKey = await getMyPublicKey();
    return await _encryptionService.calculatePublicKeyFingerprint(publicKey);
  }
  
  bool get isInitialized => _initialized;
}
