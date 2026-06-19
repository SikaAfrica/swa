import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:logger/logger.dart';

/// Service WebSocket pour les messages chat en temps réel
class SwaChatWebSocketService {
  final Logger _logger = Logger();
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  
  // Stream controller pour diffuser les messages reçus
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  
  bool _isConnected = false;
  String? _currentConversationId;
  String? _token;

  /// Connecter au WebSocket pour une conversation
  Future<void> connect({
    required String conversationId,
    required String baseUrl,
    String? token,
  }) async {
    if (_isConnected && _currentConversationId == conversationId) {
      _logger.i('WebSocket déjà connecté à $conversationId');
      return;
    }

    // Déconnecter si déjà connecté à une autre conversation
    await disconnect();

    _currentConversationId = conversationId;
    _token = token;

    try {
      // Convertir http:// ou https:// en ws:// ou wss://
      final wsUrl = baseUrl.replaceFirst('http://', 'ws://').replaceFirst('https://', 'wss://');
      final fullUrl = '$wsUrl/ws/chat/$conversationId${token != null ? '?token=$token' : ''}';
      
      _logger.i('Connexion WebSocket: $fullUrl');
      
      _channel = WebSocketChannel.connect(Uri.parse(fullUrl));
      
      _subscription = _channel!.stream.listen(
        (data) => _onMessage(data),
        onError: (error) => _logger.e('WebSocket error: $error'),
        onDone: () {
          _logger.i('WebSocket déconnecté');
          _isConnected = false;
        },
      );

      _isConnected = true;
      _logger.i('WebSocket connecté avec succès');
    } catch (e) {
      _logger.e('Erreur connexion WebSocket: $e');
      _isConnected = false;
      rethrow;
    }
  }

  /// Déconnecter le WebSocket
  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    _currentConversationId = null;
    _logger.i('WebSocket déconnecté manuellement');
  }

  /// Envoyer un message via WebSocket
  void sendMessage({
    required String type,
    required String content,
    String? mediaUrl,
  }) {
    if (!_isConnected || _channel == null) {
      _logger.w('WebSocket non connecté, message non envoyé');
      return;
    }

    final message = {
      'type': type,
      'content': content,
      if (mediaUrl != null) 'media_url': mediaUrl,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _channel!.sink.add(jsonEncode(message));
    _logger.i('Message envoyé via WebSocket: $type');
  }

  /// Marquer comme lu
  void markAsRead() {
    if (!_isConnected || _channel == null) return;
    
    _channel!.sink.add(jsonEncode({
      'action': 'mark_read',
      'timestamp': DateTime.now().toIso8601String(),
    }));
  }

  /// Indiquer que l'utilisateur est en train d'écrire
  void sendTypingStatus(bool isTyping) {
    if (!_isConnected || _channel == null) return;
    
    _channel!.sink.add(jsonEncode({
      'action': isTyping ? 'typing_start' : 'typing_stop',
    }));
  }

  /// Traiter un message reçu
  void _onMessage(dynamic data) {
    try {
      final message = jsonDecode(data as String) as Map<String, dynamic>;
      _logger.i('Message WebSocket reçu: ${message['type']}');
      _messageController.add(message);
    } catch (e) {
      _logger.e('Erreur parsing message WebSocket: $e');
    }
  }

  bool get isConnected => _isConnected;
  String? get currentConversationId => _currentConversationId;

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
