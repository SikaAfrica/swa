import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/swa_chat_websocket_service.dart';

/// Provider pour le service WebSocket chat
final swaChatWebSocketServiceProvider = Provider<SwaChatWebSocketService>((ref) {
  final service = SwaChatWebSocketService();
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

/// Stream provider pour les messages WebSocket en temps réel
final swaChatWebSocketMessagesProvider = StreamProvider.family<Map<String, dynamic>, String>((ref, conversationId) {
  final service = ref.watch(swaChatWebSocketServiceProvider);
  return service.messageStream.where((msg) => 
    msg['conversation_id'] == conversationId || 
    msg['conversationId'] == conversationId
  );
});
