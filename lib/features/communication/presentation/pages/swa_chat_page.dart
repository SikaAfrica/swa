import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../../../core/providers/swa_chat_websocket_provider.dart';
import '../../../../core/config/swa_environment.dart';
import '../../../../core/services/token_storage.dart';
import '../../../../core/services/auth_token_coordinator.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/call_controls.dart';
import '../widgets/typing_indicator.dart';
import '../../data/models/swa_conversation_model.dart';
import '../../../space/presentation/widgets/visite_en_ligne_sheet.dart';
import '../../../../core/widgets/swa_refresh_indicator.dart';

/// Page de chat SWA branchée sur les endpoints IDJOWLÊ
class SwaChatPage extends ConsumerStatefulWidget {
  final SwaConversation conversation;

  const SwaChatPage({super.key, required this.conversation});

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

  // Image de la propriété (contexte + envoi automatique)
  bool _showPropertyHeader = true;
  bool _isSendingPropertyImage = false;

  // Contrôles d'appel vidéo
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isVideoOn = true;
  bool _isInCall = false;

  String _extensionFromFilename(String? filename, String type) {
    if (filename != null && filename.contains('.')) {
      return filename.split('.').last.toLowerCase();
    }
    return switch (type) {
      'image' => 'jpg',
      'video' => 'mp4',
      'audio' => 'mp3',
      _ => 'bin',
    };
  }

  dynamic _mediaTypeFor(String type, String ext) {
    return switch (type) {
      'image' => DioMediaType('image', ext == 'png' ? 'png' : 'jpeg'),
      'video' => DioMediaType('video', ext),
      'audio' => DioMediaType('audio', ext == 'mp3' ? 'mpeg' : ext),
      'file' => DioMediaType('application', 'octet-stream'),
      _ => DioMediaType('application', 'octet-stream'),
    };
  }

  @override
  void initState() {
    super.initState();
    _myUserId = ref.read(authStateProvider).user?.id;
    _loadMessages()
        .then((success) {
          if (!success) {
            _logger.w('Messages non chargés, envoi de l\'image quand même');
          }
          // Envoyer l'image propriété automatiquement (pour conversations property)
          final propertyImage = widget.conversation.propertyImage;
          if (propertyImage != null &&
              propertyImage.isNotEmpty &&
              !_hasItemImageMessage(propertyImage)) {
            _sendPropertyImage();
          }
          // Note: pour les conversations market, le backend envoie déjà un message produit
          // automatiquement lors de la création de la conversation
        })
        .catchError((_) {
          _logger.w(
            'Erreur chargement messages, tentative envoi image quand même',
          );
          final propertyImage = widget.conversation.propertyImage;
          if (propertyImage != null && propertyImage.isNotEmpty) {
            _sendPropertyImage();
          }
        });
    _connectWebSocket();
    _startPolling(); // Fallback si WebSocket échoue
    _loadPendingVisit();
  }

  @override
  void dispose() {
    final wsService = ref.read(swaChatWebSocketServiceProvider);
    _wsSubscription?.cancel();
    wsService.disconnect();
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Connecter au WebSocket pour messages temps réel
  void _connectWebSocket() async {
    final wsService = ref.read(swaChatWebSocketServiceProvider);
    final baseUrl = SwaAppConfig.apiBaseUrl;
    String? token;
    try {
      token = await AuthTokenCoordinator.ensureFreshAccessToken();
    } catch (e) {
      _logger.w('Impossible de rafraîchir le token WebSocket: $e');
    }

    wsService
        .connect(
          conversationId: widget.conversation.id,
          baseUrl: baseUrl,
          token: token,
        )
        .then((_) {
          _logger.i('WebSocket connecté avec succès');
        })
        .catchError((e) {
          _logger.w('WebSocket non disponible, utilisation du polling: $e');
        });

    // Écouter les messages en temps réel
    _wsSubscription = wsService.messageStream.listen((msg) {
      if (!mounted) return;

      _logger.i('Message temps réel reçu: ${msg['type']}');
      final msgType = msg['type']?.toString() ?? 'message';

      if (msgType == 'typing') {
        // Gérer l'indicateur "en train d'écrire"
        final typingUserId =
            msg['user_id']?.toString() ?? msg['userId']?.toString();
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
        final messageId =
            msg['message_id']?.toString() ?? msg['messageId']?.toString();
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
          id:
              msg['id']?.toString() ??
              'ws_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: widget.conversation.id,
          senderId:
              msg['sender_id']?.toString() ??
              msg['senderId']?.toString() ??
              'unknown',
          senderName:
              msg['sender_name']?.toString() ??
              msg['senderName']?.toString() ??
              'Inconnu',
          content: msg['content']?.toString() ?? '',
          messageType: msgType == 'message'
              ? (msg['message_type']?.toString() ?? 'text')
              : msgType,
          mediaUrl: msg['media_url']?.toString() ?? msg['mediaUrl']?.toString(),
          createdAt:
              msg['timestamp']?.toString() ??
              msg['created_at']?.toString() ??
              DateTime.now().toIso8601String(),
          isRead: msg['sender_id']?.toString() == _myUserId,
        );

        setState(() {
          // Éviter les doublons
          _messages.removeWhere((m) => m.id == newMessage.id);
          _messages.add(newMessage);
          // Trier par date
          _messages.sort(
            (a, b) => a.createdAtDateTime.compareTo(b.createdAtDateTime),
          );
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
    final pendingFuture = ref.read(swaPendingVisitsProvider.future);
    final agentId = widget.conversation.participantId;
    try {
      final pending = await pendingFuture;
      final match = pending
          .where((v) => v.agentId == agentId || v.userId == agentId)
          .toList();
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

  Future<bool> _loadMessages({bool silent = false}) async {
    if (!silent && mounted) setState(() => _isLoading = true);

    if (!mounted) return false;

    final dio = ref.read(dioProvider);
    final convId = widget.conversation.id;

    try {
      final response = await dio.get(
        '/idjowle/conversations/$convId/messages',
        queryParameters: {'limit': 50, 'offset': 0},
      );
      final data = response.data;
      final rawList = (data is Map ? data['messages'] : null) as List?;
      if (rawList == null) return true;

      final loaded = rawList
          .map((m) {
            final map = m as Map<String, dynamic>;
            final ts =
                map['timestamp'] ??
                map['created_at'] ??
                DateTime.now().toIso8601String();
            return SwaMessage(
              id: map['id']?.toString() ?? map['_id']?.toString() ?? '',
              conversationId: convId,
              senderId: map['sender_id']?.toString() ?? '',
              senderName: map['sender_name']?.toString() ?? '',
              content: map['content']?.toString() ?? '',
              messageType: map['type']?.toString() ?? 'text',
              mediaUrl: map['media_url']?.toString(),
              createdAt: ts is DateTime
                  ? (ts as DateTime).toIso8601String()
                  : ts.toString(),
              isRead: map['is_read'] == true,
            );
          })
          .toList()
          .reversed
          .toList();

      if (!mounted) return true;
      setState(() => _messages = loaded);
      if (!silent) _scrollToBottom();
      return true;
    } catch (e) {
      _logger.w('Erreur chargement messages: $e');
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Impossible de charger les messages.'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
      return false;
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
        final ts =
            sent['timestamp'] ??
            sent['created_at'] ??
            DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? optimisticId,
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? text,
          messageType: sent['type']?.toString() ?? 'text',
          createdAt: ts is DateTime
              ? (ts as DateTime).toIso8601String()
              : ts.toString(),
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

  /// Supprimer un message (swipe gauche)
  Future<void> _deleteMessage(SwaMessage message) async {
    if (message.id.startsWith('tmp_')) {
      setState(() => _messages.removeWhere((m) => m.id == message.id));
      return;
    }

    try {
      final dio = ref.read(dioProvider);
      await dio.delete(
        '/idjowle/conversations/${widget.conversation.id}/messages/${message.id}',
      );
      if (mounted) {
        setState(() => _messages.removeWhere((m) => m.id == message.id));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Message supprimé')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur suppression: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    }
  }

  /// Modifier un message texte (swipe droite)
  Future<void> _editMessage(SwaMessage message) async {
    if (message.messageType != 'text') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seuls les messages texte peuvent être modifiés'),
        ),
      );
      return;
    }

    final controller = TextEditingController(text: message.content);
    final newContent = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le message'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nouveau message'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );

    if (newContent == null ||
        newContent.isEmpty ||
        newContent == message.content)
      return;

    if (message.id.startsWith('tmp_')) {
      setState(() {
        final index = _messages.indexWhere((m) => m.id == message.id);
        if (index >= 0) {
          _messages[index] = _messages[index].copyWith(content: newContent);
        }
      });
      return;
    }

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.patch(
        '/idjowle/conversations/${widget.conversation.id}/messages/${message.id}',
        data: {'content': newContent},
      );
      final updated = response.data['message'] as Map<String, dynamic>?;
      if (mounted && updated != null) {
        setState(() {
          final index = _messages.indexWhere((m) => m.id == message.id);
          if (index >= 0) {
            _messages[index] = _messages[index].copyWith(
              content: updated['content']?.toString() ?? newContent,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur modification: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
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
            const SnackBar(
              content: Text('Veuillez activer la localisation GPS'),
            ),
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
              const SnackBar(
                content: Text('Permission de localisation refusée'),
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Permission refusée définitivement. Activez-la dans les paramètres.',
              ),
            ),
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
      final locationContent =
          '${position.latitude},${position.longitude}|Ma position actuelle';

      // Envoyer comme message texte avec type location
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/${widget.conversation.id}/messages',
        data: {'content': locationContent, 'type': 'location'},
      );

      final sent = response.data['message'] as Map<String, dynamic>?;
      if (sent != null && mounted) {
        final ts =
            sent['timestamp'] ??
            sent['created_at'] ??
            DateTime.now().toIso8601String();
        final real = SwaMessage(
          id:
              sent['id']?.toString() ??
              sent['_id']?.toString() ??
              'loc_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? locationContent,
          messageType: 'location',
          createdAt: ts is DateTime
              ? (ts as DateTime).toIso8601String()
              : ts.toString(),
          isRead: false,
        );
        setState(() => _messages.add(real));
        _scrollToBottom();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Position partagée'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur localisation: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// Envoyer un média (image, vidéo, location, audio)
  Future<void> _sendMediaMessage(
    String type,
    File? file,
    String? content,
  ) async {
    if (type == 'location') {
      await _sendLocationMessage();
      return;
    }

    // Pour audio sur web, file peut être null (on envoie juste le nom comme content)
    if (file == null && type != 'audio') return;

    Uint8List? bytes;
    if (file != null) {
      bytes = await file.readAsBytes();
    }
    await _sendMediaBytes(type, bytes, content);
  }

  /// Vérifier si l'image d'article est déjà présente dans les messages
  bool _hasItemImageMessage(String imageUrl) {
    return _messages.any(
      (m) =>
          m.messageType == 'image' &&
          m.mediaUrl != null &&
          (m.mediaUrl == imageUrl || m.mediaUrl!.endsWith(imageUrl)),
    );
  }

  /// Envoyer l'image de la propriété comme premier message
  Future<void> _sendPropertyImage() async {
    final imageUrl = widget.conversation.propertyImage;
    if (imageUrl == null || imageUrl.isEmpty || _isSendingPropertyImage) return;

    setState(() => _isSendingPropertyImage = true);
    try {
      await _sendMessageWithMediaUrl(
        type: 'image',
        mediaUrl: imageUrl,
        content: widget.conversation.propertyTitle ?? 'Propriété',
      );
    } catch (e) {
      _logger.w('Erreur envoi image propriété: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur envoi image propriété: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingPropertyImage = false);
    }
  }

  /// Envoyer l'image d'article market comme premier message
  Future<void> _sendMarketItemImage() async {
    final imageUrl = widget.conversation.marketItemImage;
    if (imageUrl == null || imageUrl.isEmpty || _isSendingPropertyImage) return;

    setState(() => _isSendingPropertyImage = true);
    try {
      await _sendMessageWithMediaUrl(
        type: 'image',
        mediaUrl: imageUrl,
        content: widget.conversation.marketItemTitle ?? 'Article',
      );
    } catch (e) {
      _logger.w('Erreur envoi image article: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur envoi image article: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingPropertyImage = false);
    }
  }

  /// Envoyer un message en référençant une URL media existante
  Future<void> _sendMessageWithMediaUrl({
    required String type,
    required String mediaUrl,
    String? content,
  }) async {
    final optimisticId = 'tmp_${DateTime.now().millisecondsSinceEpoch}';
    final dio = ref.read(dioProvider);

    final optimistic = SwaMessage(
      id: optimisticId,
      conversationId: widget.conversation.id,
      senderId: _myUserId ?? 'me',
      senderName: 'Vous',
      content: content ?? '',
      messageType: type,
      mediaUrl: mediaUrl,
      createdAt: DateTime.now().toIso8601String(),
      isRead: false,
    );
    setState(() => _messages.add(optimistic));
    _scrollToBottom();

    try {
      final response = await dio.post(
        '/idjowle/conversations/${widget.conversation.id}/messages',
        data: {'content': content ?? '', 'type': type, 'media_url': mediaUrl},
      );

      final sent = response.data['message'] as Map<String, dynamic>?;
      if (sent != null && mounted) {
        final ts =
            sent['timestamp'] ??
            sent['created_at'] ??
            DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? optimisticId,
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? content ?? '',
          messageType: sent['type']?.toString() ?? type,
          mediaUrl: sent['media_url']?.toString() ?? mediaUrl,
          createdAt: ts is DateTime
              ? (ts as DateTime).toIso8601String()
              : ts.toString(),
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
            content: Text('Erreur envoi image: $e'),
            backgroundColor: SwaTheme.errorColor,
          ),
        );
      }
    }
  }

  /// Envoyer un média à partir de bytes (upload + message)
  Future<void> _sendMediaBytes(
    String type,
    Uint8List? bytes,
    String? content,
  ) async {
    if (bytes == null && type != 'audio') return;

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

    String? mediaUrl;

    try {
      // 1. Upload du fichier (si présent)
      if (bytes != null) {
        final filename =
            content ?? 'media_${DateTime.now().millisecondsSinceEpoch}';
        final ext = _extensionFromFilename(filename, type);

        final formData = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            bytes,
            filename: '$filename.$ext',
            contentType: _mediaTypeFor(type, ext),
          ),
        });

        final uploadRes = await dio.post('/swa/upload', data: formData);
        mediaUrl = uploadRes.data['media_url'] as String?;

        if (mediaUrl == null) throw Exception('Upload échoué');

        // Mettre à jour le message optimiste avec l'URL uploadée
        setState(() {
          final index = _messages.indexWhere((m) => m.id == optimisticId);
          if (index >= 0) {
            _messages[index] = _messages[index].copyWith(mediaUrl: mediaUrl);
          }
        });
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
        final ts =
            sent['timestamp'] ??
            sent['created_at'] ??
            DateTime.now().toIso8601String();
        final real = SwaMessage(
          id: sent['id']?.toString() ?? sent['_id']?.toString() ?? optimisticId,
          conversationId: widget.conversation.id,
          senderId: sent['sender_id']?.toString() ?? _myUserId ?? 'me',
          senderName: 'Vous',
          content: sent['content']?.toString() ?? content ?? '',
          messageType: sent['type']?.toString() ?? type,
          mediaUrl: sent['media_url']?.toString() ?? mediaUrl,
          createdAt: ts is DateTime
              ? (ts as DateTime).toIso8601String()
              : ts.toString(),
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
          if (widget.conversation.type == 'swa_visit') _buildCallControls(),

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
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Text(
            widget.conversation.displaySubtitle,
            style: TextStyle(fontSize: 12, color: SwaTheme.textSecondaryColor),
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
    final isProperty = widget.conversation.type == 'swa_property';
    final isMarket = widget.conversation.type == 'swa_market';
    if ((isProperty || isMarket) && _showPropertyHeader) {
      final imageUrl = isMarket
          ? widget.conversation.marketItemImage
          : widget.conversation.propertyImage;
      final title = isMarket
          ? widget.conversation.marketItemTitle
          : widget.conversation.propertyTitle;
      final price = isMarket
          ? widget.conversation.marketItemPrice
          : widget.conversation.propertyPrice;
      final fallbackIcon = isMarket
          ? Icons.storefront_outlined
          : Icons.home_outlined;
      return GestureDetector(
        onTap: () {
          if (isProperty && widget.conversation.propertyId != null) {
            context.push('/property/${widget.conversation.propertyId}');
          } else if (isMarket) {
            context.push('/market');
          }
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: SwaTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SwaTheme.primaryColor.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              if (imageUrl != null && imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    SwaAppConfig.mediaUrl(imageUrl),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56,
                      height: 56,
                      color: SwaTheme.backgroundColor,
                      child: Icon(fallbackIcon, color: SwaTheme.primaryColor),
                    ),
                  ),
                ),
              if (imageUrl != null && imageUrl.isNotEmpty)
                const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? (isMarket ? 'Article' : 'Propriété'),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: SwaTheme.primaryColor,
                      ),
                    ),
                    if (price != null)
                      Text(
                        price,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: SwaTheme.textSecondaryColor,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showPropertyHeader = false),
                icon: Icon(
                  Icons.close,
                  color: SwaTheme.textSecondaryColor,
                  size: 18,
                ),
                tooltip: 'Masquer',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
            ],
          ),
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
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.video_call, color: Colors.green, size: 20),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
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

    return SwaRefreshIndicator(
      onRefresh: () async {
        await _loadMessages();
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount:
            sortedMessages.length +
            (dateSeparators.length) +
            (_typingUsers.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Afficher typing indicator en dernier
          if (index >= sortedMessages.length + dateSeparators.length) {
            if (_typingUsers.isNotEmpty) {
              final typingUserId = _typingUsers.keys.first;
              final userName = sortedMessages
                  .firstWhere(
                    (m) => m.senderId == typingUserId,
                    orElse: () => sortedMessages.first,
                  )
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

            Widget messageWidget = Column(
              crossAxisAlignment: isFromMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () => _showReactionPicker(message.id),
                  child: MessageBubble(
                    message: message,
                    isFromMe: isFromMe,
                    conversation: widget.conversation,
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

            if (isFromMe) {
              messageWidget = Dismissible(
                key: ValueKey('msg_${message.id}'),
                direction: DismissDirection.horizontal,
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.endToStart) {
                    await _deleteMessage(message);
                  } else if (direction == DismissDirection.startToEnd) {
                    await _editMessage(message);
                  }
                  return false;
                },
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20),
                  color: SwaTheme.primaryColor,
                  child: const Icon(Icons.edit, color: Colors.white),
                ),
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: SwaTheme.errorColor,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: messageWidget,
              );
            }

            return messageWidget;
          }

          return const SizedBox.shrink();
        },
      ),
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
          wsService.sendMessage(type: 'reaction', content: emoji);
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
              icon: Icon(
                Icons.videocam_off,
                color: SwaTheme.textSecondaryColor,
              ),
            ),
          );
        }
        if (_pendingVisitId != null) {
          return _isRequestingVisit
              ? const SizedBox(
                  width: 36,
                  height: 36,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : TextButton.icon(
                  onPressed: _onAccepter,
                  icon: const Icon(
                    Icons.check_circle,
                    size: 18,
                    color: Colors.green,
                  ),
                  label: const Text(
                    'Accepter',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
            _buildDetailRow(
              'Créée le',
              widget.conversation.createdAtDateTime.toString().split(' ')[0],
            ),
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
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
