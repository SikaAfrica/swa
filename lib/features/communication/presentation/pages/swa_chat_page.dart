import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/swa_chat_websocket_provider.dart';
import '../../../../core/config/swa_environment.dart';
import '../../../../core/services/token_storage.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/call_controls.dart';
import '../widgets/typing_indicator.dart';
import '../../data/models/swa_conversation_model.dart';
import '../../../space/presentation/widgets/visite_en_ligne_sheet.dart';

/// Page de chat SWA branchée sur les endpoints IDJOWLÊ
class SwaChatPage extends ConsumerStatefulWidget {
  final SwaConversation conversation;

  const SwaChatPage({
    super.key,
    required this.conversation,
  });

  @override
  ConsumerState<SwaChatPage> createState() => _SwaChatPageState();
}

class _SwaChatPageState extends ConsumerState<SwaChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Logger _logger = Logger();
  bool _isLoading = false;
  bool _isSending = false;
  bool _isRequestingVisit = false;
  List<SwaMessage> _messages = [];
  Timer? _pollTimer;
  String? _myUserId;
  String? _pendingVisitId;
  StreamSubscription? _wsSubscription;
  
  // Typing indicator
  Map<String, bool> _typingUsers = {}; // user_id -> is_typing
  Timer? _typingTimer;
  
  // Réactions
  Map<String, List<String>> _messageReactions = {}; // message_id -> [emoji]

  // Contrôles d'appel vidéo
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isVideoOn = true;
  bool _isInCall = false;

  @override
  void initState() {
    super.initState();
    _myUserId = ref.read(authStateProvider).user?.id;
    _loadMessages();
    _connectWebSocket();
    _startPolling(); // Fallback si WebSocket échoue
    _loadPendingVisit();
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    ref.read(swaChatWebSocketServiceProvider).disconnect();
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Connecter au WebSocket pour messages temps réel
  void _connectWebSocket() async {
    final wsService = ref.read(swaChatWebSocketServiceProvider);
    final tokenStorage = TokenStorage();
    final token = await tokenStorage.readAccessToken();
    final baseUrl = SwaAppConfig.apiBaseUrl;
    
    wsService.connect(
      conversationId: widget.conversation.id,
      baseUrl: baseUrl,
      token: token,
    ).then((_) {
      _logger.i('WebSocket connecté avec succès');
    }).catchError((e) {
      _logger.w('WebSocket non disponible, utilisation du polling: $e');
    });

    // Écouter les messages en temps réel
    _wsSubscription = wsService.messageStream.listen((msg) {
      if (!mounted) return;
      
      _logger.i('Message temps réel reçu: ${msg['type']}');
      final msgType = msg['type']?.toString() ?? 'message';
      
      if (msgType == 'typing') {
        // Gérer l'indicateur "en train d'écrire"
        final typingUserId = msg['user_id']?.toString() ?? msg['userId']?.toString();
        final isTyping = msg['is_typing'] ?? msg['isTyping'] ?? false;
        
        if (typingUserId != null && typingUserId != _myUserId) {
          setState(() {
            _typingUsers[typingUserId] = isTyping;
          });
          
          // Arrêter automatiquement après 3 secondes
          _typingTimer?.cancel();
          _typingTimer = Timer(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() {
                _typingUsers.remove(typingUserId);
              });
            }
          });
        }
      } else if (msgType == 'read_receipt') {
        // Gérer l'accusé de lecture
        final messageId = msg['message_id']?.toString() ?? msg['messageId']?.toString();
        if (messageId != null) {
          setState(() {
            final index = _messages.indexWhere((m) => m.id == messageId);
            if (index != -1) {
              // Marquer comme lu
              // Note: SwaMessage est immutable, on remplace l'objet
              final oldMsg = _messages[index];
              // _messages[index] = oldMsg.copyWith(isRead: true); // si copyWith existe
            }
          });
        }
      } else {
        // Message normal
        final newMessage = SwaMessage(
          id: msg['id']?.toString() ?? 'ws_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: widget.conversation.id,
          senderId: msg['sender_id']?.toString() ?? msg['senderId']?.toString() ?? 'unknown',
          senderName: msg['sender_name']?.toString() ?? msg['senderName']?.toString() ?? 'Inconnu',
          content: msg['content']?.toString() ?? '',
          messageType: msgType == 'message' ? (msg['message_type']?.toString() ?? 'text') : msgType,
          mediaUrl: msg['media_url']?.toString() ?? msg['mediaUrl']?.toString(),
          createdAt: msg['timestamp']?.toString() ?? msg['created_at']?.toString() ?? DateTime.now().toIso8601String(),
          isRead: msg['sender_id']?.toString() == _myUserId,
        );

        setState(() {
          // Éviter les doublons
          _messages.removeWhere((m) => m.id == newMessage.id);
          _messages.add(newMessage);
          // Trier par date
          _messages.sort((a, b) => a.createdAtDateTime.compareTo(b.createdAtDateTime));
        });
        _scrollToBottom();
      }
    });
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) _loadMessages(silent: true);
    });
  }

  Future<void> _loadPendingVisit() async {
    try {
      final pending = await ref.read(swaPendingVisitsProvider.future);
      final agentId = widget.conversation.participantId;
      final match = pending.where((v) => v.agentId == agentId || v.userId == agentId).toList();
      final newId = match.isNotEmpty ? match.first.id : null;
      if (newId != _pendingVisitId && mounted) {
        setState(() => _pendingVisitId = newId);
      }
    } catch (_) {}
  }

  void _onDemander() {
    showVisiteEnLigneSheet(
      context,
      propertyId: widget.conversation.propertyId,
      agentId: widget.conversation.participantId,
      conversationId: widget.conversation.id,
    );
  }

  Future<void> _onAccepter() async {
    if (_isRequestingVisit || _pendingVisitId == null) return;
    setState(() => _isRequestingVisit = true);
    try {
      await acceptVisit(ref, _pendingVisitId!);
      if (mounted) {
        setState(() => _pendingVisitId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visite acceptée ! Elle apparaît dans vos visites.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isRequestingVisit = false);
    }
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);

    try {
      final dio = ref.read(dioProvider);
      final convId = widget.conversation.id;
      final response = await dio.get(
        '/idjowle/conversations/$convId/messages',
        queryParameters: {'limit': 50, 'offset': 0},
      );
      final data = response.data;
      final rawList = (data is Map ? data['messages'] : null) as List?;
      if (rawList == null) return;

      final loaded = rawList.map((m) {
        final map = m as Map<String, dynamic>;
        final ts = map['timestamp'] ?? map['created_at'] ?? DateTime.now().toIso8601String();
        return SwaMessage(
          id: map['id']?.toString() ?? map['_id']?.toString() ?? '',
          conversationId: convId,
          senderId: map['sender_id']?.toString() ?? '',
          senderName: map['sender_name']?.toString() ?? '',
          content: map['content']?.toString() ?? '',
          messageType: map['type']?.toString() ?? 'text',
          createdAt: ts is DateTime ? (ts as DateTime).toIso8601String() : ts.toString(),
          isRead: map['is_read'] == true,
        );
      }).toList().reversed.toList();

      if (!mounted) return;
      setState(() => _messages = loaded);
      if (!silent) _scrollToBottom();
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Impossible de charger les messages.'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (!silent && mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    _messageController.clear();
    setState(() => _isSending = true);

    final optimisticId = 'tmp_${DateTime.now().millisecondsSinceEpoch}';
    final optimistic = SwaMessage(
      id: optimisticId,
      conversationId: widget.conversation.id,
      senderId: _myUserId ?? 'me',
      senderName: 'Vous',
      content: text,
      messageType: 'text',
      createdAt: DateTime.now().toIso8601String(),
      isRead: false,
    );
    setState(() => _messages.add(optimistic));
    _scrollToBottom();

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/${widget.conversation.id}/messages',
        data: {'content': text, 'type': 'text'},
      );
      final sent = response.data['message'] as Map<String, dynamic>?;
      if (sent != null && mounted) {
        final ts = sent['timestamp'] ?? sent['created_at'] ?? DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? optimisticId,
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? text,
          messageType: sent['type']?.toString() ?? 'text',
          createdAt: ts is DateTime ? (ts as DateTime).toIso8601String() : ts.toString(),
          isRead: false,
        );
        setState(() {
          _messages.removeWhere((m) => m.id == optimisticId);
          _messages.add(real);
        });
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _messages.removeWhere((m) => m.id == optimisticId));
        _messageController.text = text;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Erreur d\'envoi. Réessayez.'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Envoyer la position GPS actuelle
  Future<void> _sendLocationMessage() async {
    // Demander permission et récupérer position
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Vérifier si le service GPS est activé
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez activer la localisation GPS')),
          );
        }
        return;
      }

      // Vérifier les permissions
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Permission de localisation refusée')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission refusée définitivement. Activez-la dans les paramètres.')),
          );
        }
        return;
      }

      // Récupérer la position
      setState(() => _isSending = true);
      
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Format: "lat,lng|adresse"
      final locationContent = '${position.latitude},${position.longitude}|Ma position actuelle';

      // Envoyer comme message texte avec type location
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/${widget.conversation.id}/messages',
        data: {
          'content': locationContent,
          'type': 'location',
        },
      );

      final sent = response.data['message'] as Map<String, dynamic>?;
      if (sent != null && mounted) {
        final ts = sent['timestamp'] ?? sent['created_at'] ?? DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? 'loc_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? locationContent,
          messageType: 'location',
          createdAt: ts is DateTime ? (ts as DateTime).toIso8601String() : ts.toString(),
          isRead: false,
        );
        setState(() => _messages.add(real));
        _scrollToBottom();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Position partagée'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur localisation: $e'), backgroundColor: SwaTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// Envoyer un média (image, vidéo, location, audio)
  Future<void> _sendMediaMessage(String type, File? file, String? content) async {
    if (type == 'location') {
      await _sendLocationMessage();
      return;
    }

    // Pour audio sur web, file peut être null (on envoie juste le nom comme content)
    if (file == null && type != 'audio') return;

    setState(() => _isSending = true);

    final optimisticId = 'tmp_${DateTime.now().millisecondsSinceEpoch}';
    final dio = ref.read(dioProvider);

    // Message optimiste
    final optimistic = SwaMessage(
      id: optimisticId,
      conversationId: widget.conversation.id,
      senderId: _myUserId ?? 'me',
      senderName: 'Vous',
      content: content ?? '',
      messageType: type,
      createdAt: DateTime.now().toIso8601String(),
      isRead: false,
    );
    setState(() => _messages.add(optimistic));
    _scrollToBottom();

    try {
      String? mediaUrl;
      
      // 1. Upload du fichier (si présent)
      if (file != null) {
        final bytes = await file.readAsBytes();
        final filename = content ?? 'media_${DateTime.now().millisecondsSinceEpoch}';
        final ext = type == 'image' ? 'jpg' : 'mp4';
        
        final formData = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            bytes,
            filename: '$filename.$ext',
            contentType: type == 'image' 
              ? DioMediaType('image', 'jpeg')
              : DioMediaType('video', 'mp4'),
          ),
        });

        final uploadRes = await dio.post('/swa/upload', data: formData);
        mediaUrl = uploadRes.data['media_url'] as String?;
        
        if (mediaUrl == null) throw Exception('Upload échoué');
      }

      // 2. Envoi du message avec l'URL (ou sans pour audio web)
      final response = await dio.post(
        '/idjowle/conversations/${widget.conversation.id}/messages',
        data: {
          'content': content ?? '',
          'type': type,
          if (mediaUrl != null) 'media_url': mediaUrl,
        },
      );

      final sent = response.data['message'] as Map<String, dynamic>?;
      if (sent != null && mounted) {
        final ts = sent['timestamp'] ?? sent['created_at'] ?? DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? optimisticId,
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? content ?? '',
          messageType: sent['type']?.toString() ?? type,
          mediaUrl: sent['media_url']?.toString() ?? mediaUrl,
          createdAt: ts is DateTime ? (ts as DateTime).toIso8601String() : ts.toString(),
          isRead: false,
        );
        setState(() {
          _messages.removeWhere((m) => m.id == optimisticId);
          _messages.add(real);
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _messages.removeWhere((m) => m.id == optimisticId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur envoi $type: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // En-tête avec informations de conversation
          _buildConversationHeader(),
          
          // Liste des messages
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildMessagesList(),
          ),
          
          // Contrôles d'appel (si applicable)
          if (widget.conversation.type == 'swa_visit')
            _buildCallControls(),
          
          MessageInput(
            controller: _messageController,
            onSend: _isSending ? () {} : _sendMessage,
            onAttachmentSelected: _isSending ? null : _sendMediaMessage,
            placeholder: _isSending ? 'Envoi...' : 'Tapez votre message...',
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: SwaTheme.surfaceColor,
      foregroundColor: SwaTheme.textColor,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.conversation.displayName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            widget.conversation.displaySubtitle,
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
      actions: [
        // Bouton Demander / Accepter visite live
        _buildVisitActionButton(),
        // Bouton d'appel vidéo pour les visites en cours
        if (widget.conversation.type == 'swa_visit')
          IconButton(
            onPressed: _startVideoCall,
            icon: const Icon(Icons.video_call),
            tooltip: 'Démarrer un appel vidéo',
          ),
        
        // Bouton d'informations
        IconButton(
          onPressed: _showConversationDetails,
          icon: const Icon(Icons.info_outline),
          tooltip: 'Détails de la conversation',
        ),
      ],
    );
  }

  Widget _buildConversationHeader() {
    if (widget.conversation.type == 'swa_property') {
      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: SwaTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: SwaTheme.primaryColor.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.home_outlined,
              color: SwaTheme.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Propriété: ${widget.conversation.propertyTitle ?? 'Non spécifiée'}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: SwaTheme.primaryColor,
                    ),
                  ),
                  if (widget.conversation.propertyId != null)
                    Text(
                      'ID: ${widget.conversation.propertyId}',
                      style: TextStyle(
                        fontSize: 12,
                        color: SwaTheme.textSecondaryColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (widget.conversation.type == 'swa_visit') {
      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.green.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.video_call,
              color: Colors.green,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visite immobilière en cours',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  if (widget.conversation.propertyTitle != null)
                    Text(
                      widget.conversation.propertyTitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: SwaTheme.textSecondaryColor,
                      ),
                    ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _startVideoCall,
              icon: const Icon(Icons.videocam, size: 16),
              label: const Text('Rejoindre'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildMessagesList() {
    final sortedMessages = List<SwaMessage>.from(_messages)
      ..sort((a, b) => a.createdAtDateTime.compareTo(b.createdAtDateTime));

    // Calculer les indices où afficher les séparateurs de date
    final dateSeparators = <int, DateTime>{};
    DateTime? lastDate;
    
    for (int i = 0; i < sortedMessages.length; i++) {
      final msgDate = DateTime(
        sortedMessages[i].createdAtDateTime.year,
        sortedMessages[i].createdAtDateTime.month,
        sortedMessages[i].createdAtDateTime.day,
      );
      
      if (lastDate == null || msgDate != lastDate) {
        dateSeparators[i] = msgDate;
        lastDate = msgDate;
      }
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: sortedMessages.length + (dateSeparators.length) + (_typingUsers.isNotEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        // Afficher typing indicator en dernier
        if (index >= sortedMessages.length + dateSeparators.length) {
          if (_typingUsers.isNotEmpty) {
            final typingUserId = _typingUsers.keys.first;
            final userName = sortedMessages
                .firstWhere((m) => m.senderId == typingUserId, orElse: () => sortedMessages.first)
                .senderName;
            return TypingIndicator(userName: userName);
          }
          return const SizedBox.shrink();
        }

        // Trouver le message correspondant (en tenant compte des séparateurs)
        int messageIndex = index;
        int separatorsBefore = 0;
        
        for (final sepIndex in dateSeparators.keys.toList()..sort()) {
          if (sepIndex + separatorsBefore <= index) {
            separatorsBefore++;
            messageIndex--;
          }
        }

        // Afficher séparateur de date si nécessaire
        if (dateSeparators.containsKey(messageIndex)) {
          return DateSeparator(date: dateSeparators[messageIndex]!);
        }

        if (messageIndex >= 0 && messageIndex < sortedMessages.length) {
          final message = sortedMessages[messageIndex];
          final isFromMe = _myUserId != null && message.senderId == _myUserId;
          final reactions = _messageReactions[message.id] ?? [];

          return Column(
            crossAxisAlignment: isFromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onLongPress: () => _showReactionPicker(message.id),
                child: MessageBubble(
                  message: message,
                  isFromMe: isFromMe,
                ),
              ),
              if (reactions.isNotEmpty)
                MessageReactions(
                  reactions: reactions,
                  onReactionTap: (emoji) => _showReactionPicker(message.id),
                  isFromMe: isFromMe,
                ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _showReactionPicker(String messageId) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ReactionPicker(
        onReactionSelected: (emoji) {
          setState(() {
            if (!_messageReactions.containsKey(messageId)) {
              _messageReactions[messageId] = [];
            }
            if (!_messageReactions[messageId]!.contains(emoji)) {
              _messageReactions[messageId]!.add(emoji);
            }
          });
          
          // Envoyer au backend via WebSocket
          final wsService = ref.read(swaChatWebSocketServiceProvider);
          wsService.sendMessage(
            type: 'reaction',
            content: emoji,
          );
        },
      ),
    );
  }

  Widget _buildCallControls() {
    return CallControls(
      isVideoCall: true,
      isMuted: _isMuted,
      isSpeakerOn: _isSpeakerOn,
      isVideoOn: _isVideoOn,
      onToggleMute: () {
        setState(() => _isMuted = !_isMuted);
        _updateCallState();
      },
      onToggleSpeaker: () {
        setState(() => _isSpeakerOn = !_isSpeakerOn);
        _updateCallState();
      },
      onToggleVideo: () {
        setState(() => _isVideoOn = !_isVideoOn);
        _updateCallState();
      },
      onEndCall: () {
        setState(() => _isInCall = false);
        Navigator.of(context).pop();
      },
    );
  }

  void _updateCallState() {
    // TODO: Envoyer l'état à IDJOWLÊ via API
    // Pour l'instant on met juste à jour l'UI localement
  }

  Future<void> _startVideoCall() async {
    setState(() => _isInCall = true);
    
    try {
      final dio = ref.read(dioProvider);
      
      // 1. Récupérer ou créer la session de visite IDJOWLÊ
      final response = await dio.post(
        '/swa/idjowle/visits/start',
        data: {
          'conversation_id': widget.conversation.id,
          'property_id': widget.conversation.propertyId,
          'participant_ids': [widget.conversation.participantId, _myUserId],
        },
      );
      
      if (response.statusCode != 200 || response.data['call_url'] == null) {
        throw Exception('Impossible de démarrer la visite');
      }
      
      final callUrl = response.data['call_url'] as String;
      final callId = response.data['call_id']?.toString();
      
      _logger.i('Visite IDJOWLÊ démarrée: $callId');
      
      // 2. Ouvrir l'URL de l'appel dans une WebView ou navigateur
      final uri = Uri.parse(callUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Impossible d\'ouvrir l\'appel vidéo');
      }
      
    } catch (e) {
      _logger.e('Erreur démarrage appel vidéo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur appel vidéo: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() => _isInCall = false);
    }
  }

  Widget _buildVisitActionButton() {
    final agentId = widget.conversation.participantId;
    final subAsync = ref.watch(agentSubscriptionStatusProvider(agentId));

    return subAsync.when(
      loading: () => const SizedBox(
        width: 36,
        height: 36,
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (sub) {
        if (!sub.hasPro) {
          return Tooltip(
            message: 'Agent sans abonnement Pro',
            child: IconButton(
              onPressed: null,
              icon: Icon(Icons.videocam_off, color: SwaTheme.textSecondaryColor),
            ),
          );
        }
        if (_pendingVisitId != null) {
          return _isRequestingVisit
              ? const SizedBox(
                  width: 36, height: 36,
                  child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton.icon(
                  onPressed: _onAccepter,
                  icon: const Icon(Icons.check_circle, size: 18, color: Colors.green),
                  label: const Text('Accepter', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                );
        }
        return Tooltip(
          message: 'Demander une visite en live',
          child: IconButton(
            onPressed: _onDemander,
            icon: Icon(Icons.videocam_outlined, color: SwaTheme.primaryColor),
          ),
        );
      },
    );
  }

  void _showConversationDetails() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails de la conversation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Type', widget.conversation.type),
            _buildDetailRow('Participant', widget.conversation.participantName),
            if (widget.conversation.propertyTitle != null)
              _buildDetailRow('Propriété', widget.conversation.propertyTitle!),
            if (widget.conversation.agentName != null)
              _buildDetailRow('Agent', widget.conversation.agentName!),
            _buildDetailRow('Messages', '${_messages.length}'),
            _buildDetailRow('Créée le', widget.conversation.createdAtDateTime.toString().split(' ')[0]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
