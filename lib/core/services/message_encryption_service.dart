import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ===============================================================
/// IDJOWLÊ - MESSAGE ENCRYPTION SERVICE V2 (STUB)
/// ===============================================================
///
/// TEMPORAIREMENT DÉSACTIVÉ POUR COMPILATION
/// Les fonctions retournent des stubs pour permettre la compilation

class MessageEncryptionService {
  static final MessageEncryptionService _instance =
      MessageEncryptionService._internal();

  factory MessageEncryptionService() => _instance;

  MessageEncryptionService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  bool _initialized = false;
  bool get initialized => _initialized;

  Future<void> init() async {
    _initialized = true;
    debugPrint('⚠️ MessageEncryptionService stub initialized (encryption disabled)');
  }

  Future<void> initialize({
    required String apiBaseUrl,
    required String authToken,
  }) async {
    _initialized = true;
    debugPrint('⚠️ MessageEncryptionService stub initialized (encryption disabled)');
  }

  Future<String?> getMyPublicKey() async {
    return await _secureStorage.read(key: 'idjowle_public_key');
  }

  Future<void> generateAndStoreIdentityKeyPair() async {
    debugPrint('⚠️ generateAndStoreIdentityKeyPair disabled');
  }

  Future<Map<String, dynamic>> encryptMessage(
    String plaintext, {
    required String recipientUserId,
    required String conversationId,
    String? senderUserId,
  }) async {
    debugPrint('⚠️ encryptMessage disabled, returning plaintext');
    return {
      'conversation_id': conversationId,
      'recipient_id': recipientUserId,
      'sender_id': senderUserId,
      'message': plaintext,
      'version': 3,
      'algorithm': 'disabled',
    };
  }

  Future<Map<String, dynamic>> getPrekeyBundle() async {
    debugPrint('⚠️ getPrekeyBundle disabled');
    return {};
  }

  Future<Map<String, dynamic>> publishMyPrekeys() async {
    debugPrint('⚠️ publishMyPrekeys disabled');
    return {};
  }

  Future<Map<String, dynamic>> decryptMessageFull({
    required Map<String, dynamic> encryptedMessage,
    required String senderUserId,
    required String recipientUserId,
  }) async {
    debugPrint('⚠️ decryptMessageFull disabled');
    return encryptedMessage;
  }

  Future<Map<String, dynamic>> encryptAndSendMessage(
    String plaintext, {
    required String recipientUserId,
    required String conversationId,
    String? senderUserId,
  }) async {
    debugPrint('⚠️ encryptAndSendMessage disabled');
    return await encryptMessage(
      plaintext,
      recipientUserId: recipientUserId,
      conversationId: conversationId,
      senderUserId: senderUserId,
    );
  }

  Future<String> getMyPublicKeyFromStorage() async {
    return await _secureStorage.read(key: 'idjowle_public_key') ?? '';
  }

  Future<String> calculatePublicKeyFingerprint(String publicKey) async {
    debugPrint('⚠️ calculatePublicKeyFingerprint disabled');
    return 'disabled';
  }

  Future<String> initiateX3DH({
    required String recipientPublicKey,
  }) async {
    debugPrint('⚠️ initiateX3DH disabled');
    return '';
  }

  Future<String> respondX3DH({
    required String senderPublicKey,
    required String x3dhInitMessage,
  }) async {
    debugPrint('⚠️ respondX3DH disabled');
    return '';
  }

  String _encodeBase64(List<int> bytes) {
    return base64Encode(bytes);
  }

  List<int> _decodeBase64(String str) {
    return base64Decode(str);
  }
}
