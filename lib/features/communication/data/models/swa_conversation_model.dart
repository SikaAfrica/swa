import 'package:json_annotation/json_annotation.dart';

part 'swa_conversation_model.g.dart';

/// Modèle de conversation SWA
@JsonSerializable()
class SwaConversation {
  final String id;
  final String participantId;
  final String participantName;
  final String lastMessage;
  final String createdAt;
  final String type;
  final Map<String, dynamic> context;
  final bool isRead;
  final int unreadCount;
  final String? lastMessageTime;
  final String? propertyId;
  final String? propertyTitle;
  final String? propertyPrice;
  final String? propertyImage;
  final String? marketItemId;
  final String? marketItemTitle;
  final String? marketItemPrice;
  final String? marketItemImage;
  final String? visitId;
  final String? agentId;
  final String? agentName;

  const SwaConversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.lastMessage,
    required this.createdAt,
    required this.type,
    required this.context,
    this.isRead = false,
    this.unreadCount = 0,
    this.lastMessageTime,
    this.propertyId,
    this.propertyTitle,
    this.propertyPrice,
    this.propertyImage,
    this.marketItemId,
    this.marketItemTitle,
    this.marketItemPrice,
    this.marketItemImage,
    this.visitId,
    this.agentId,
    this.agentName,
  });

  factory SwaConversation.fromJson(Map<String, dynamic> json) =>
      _$SwaConversationFromJson(json);

  Map<String, dynamic> toJson() => _$SwaConversationToJson(this);

  /// Getters pour l'affichage
  String get displayName {
    switch (type) {
      case 'swa_property':
        return propertyTitle ?? 'Propriété';
      case 'swa_visit':
        return 'Visite: ${propertyTitle ?? 'Propriété'}';
      case 'swa_agent':
        return agentName ?? 'Agent';
      case 'swa_support':
        return 'Support SWA';
      default:
        return participantName;
    }
  }

  String get displaySubtitle {
    switch (type) {
      case 'swa_property':
        return 'Discussion sur la propriété';
      case 'swa_visit':
        return 'Visite en cours';
      case 'swa_agent':
        return 'Agent immobilier';
      case 'swa_support':
        return 'Support client';
      default:
        return lastMessage;
    }
  }

  bool get hasUnreadMessages => unreadCount > 0;

  String get unreadBadge {
    if (unreadCount > 99) return '99+';
    return unreadCount.toString();
  }

  DateTime get createdAtDateTime {
    return DateTime.parse(createdAt);
  }

  DateTime? get lastMessageDateTime {
    if (lastMessageTime == null) return null;
    return DateTime.parse(lastMessageTime!);
  }

  /// Vérifier si la conversation est active
  bool get isActive {
    switch (type) {
      case 'swa_visit':
        return true; // Les visites sont toujours actives
      case 'swa_property':
        return propertyId != null;
      case 'swa_agent':
        return agentId != null;
      default:
        return true;
    }
  }

  /// Obtenir l'icône pour le type de conversation
  String get iconType {
    switch (type) {
      case 'swa_property':
        return 'home';
      case 'swa_visit':
        return 'video_camera';
      case 'swa_agent':
        return 'person';
      case 'swa_support':
        return 'support_agent';
      default:
        return 'chat';
    }
  }

  /// Copier avec mise à jour
  SwaConversation copyWith({
    String? id,
    String? participantId,
    String? participantName,
    String? lastMessage,
    String? createdAt,
    String? type,
    Map<String, dynamic>? context,
    bool? isRead,
    int? unreadCount,
    String? lastMessageTime,
    String? propertyId,
    String? propertyTitle,
    String? propertyPrice,
    String? propertyImage,
    String? marketItemId,
    String? marketItemTitle,
    String? marketItemPrice,
    String? marketItemImage,
    String? visitId,
    String? agentId,
    String? agentName,
  }) {
    return SwaConversation(
      id: id ?? this.id,
      participantId: participantId ?? this.participantId,
      participantName: participantName ?? this.participantName,
      lastMessage: lastMessage ?? this.lastMessage,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      context: context ?? this.context,
      isRead: isRead ?? this.isRead,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      propertyId: propertyId ?? this.propertyId,
      propertyTitle: propertyTitle ?? this.propertyTitle,
      propertyPrice: propertyPrice ?? this.propertyPrice,
      propertyImage: propertyImage ?? this.propertyImage,
      marketItemId: marketItemId ?? this.marketItemId,
      marketItemTitle: marketItemTitle ?? this.marketItemTitle,
      marketItemPrice: marketItemPrice ?? this.marketItemPrice,
      marketItemImage: marketItemImage ?? this.marketItemImage,
      visitId: visitId ?? this.visitId,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaConversation &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SwaConversation{id: $id, participantName: $participantName, type: $type}';
  }
}

/// Modèle de message SWA
@JsonSerializable()
class SwaMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String content;
  final String messageType;
  final String createdAt;
  final bool isRead;
  final String? mediaUrl;
  final Map<String, dynamic>? metadata;

  const SwaMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.messageType,
    required this.createdAt,
    this.isRead = false,
    this.mediaUrl,
    this.metadata,
  });

  factory SwaMessage.fromJson(Map<String, dynamic> json) =>
      _$SwaMessageFromJson(json);

  Map<String, dynamic> toJson() => _$SwaMessageToJson(this);

  SwaMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? content,
    String? messageType,
    String? createdAt,
    bool? isRead,
    String? mediaUrl,
    Map<String, dynamic>? metadata,
  }) {
    return SwaMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Getters pour l'affichage
  bool get isFromMe => false; // À implémenter avec l'ID utilisateur courant

  bool get hasMedia => mediaUrl != null;

  bool get isTextMessage => messageType == 'text';

  bool get isImageMessage => messageType == 'image';

  bool get isVideoMessage => messageType == 'video';

  bool get isAudioMessage => messageType == 'audio';

  bool get isFileMessage => messageType == 'file';

  DateTime get createdAtDateTime {
    return DateTime.parse(createdAt);
  }

  /// Obtenir le format d'heure pour l'affichage
  String get displayTime {
    final time = createdAtDateTime;
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return 'À l\'instant';
    } else if (diff.inHours < 1) {
      return 'Il y a ${diff.inMinutes} min';
    } else if (diff.inDays < 1) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays}j';
    } else {
      return '${time.day}/${time.month}/${time.year}';
    }
  }

  /// Obtenir l'icône pour le type de message
  String get messageIcon {
    switch (messageType) {
      case 'image':
        return 'image';
      case 'video':
        return 'videocam';
      case 'audio':
        return 'mic';
      case 'file':
        return 'attach_file';
      case 'location':
        return 'location_on';
      case 'contact':
        return 'contact_phone';
      default:
        return 'chat';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaMessage &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SwaMessage{id: $id, senderName: $senderName, messageType: $messageType}';
  }
}

/// Modèle d'appel vidéo SWA
@JsonSerializable()
class SwaVideoCall {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String agentId;
  final String agentName;
  final String clientId;
  final String clientName;
  final String status;
  final String createdAt;
  final String? startedAt;
  final String? endedAt;
  final int? duration;
  final String? callUrl;
  final String? visitCode;

  const SwaVideoCall({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.agentId,
    required this.agentName,
    required this.clientId,
    required this.clientName,
    required this.status,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
    this.duration,
    this.callUrl,
    this.visitCode,
  });

  factory SwaVideoCall.fromJson(Map<String, dynamic> json) =>
      _$SwaVideoCallFromJson(json);

  Map<String, dynamic> toJson() => _$SwaVideoCallToJson(this);

  /// Getters pour l'affichage
  bool get isActive => status == 'active' || status == 'starting';

  bool get isEnded => status == 'ended' || status == 'cancelled';

  bool get canJoin => status == 'active' && callUrl != null;

  DateTime get createdAtDateTime {
    return DateTime.parse(createdAt);
  }

  DateTime? get startedAtDateTime {
    if (startedAt == null) return null;
    return DateTime.parse(startedAt!);
  }

  DateTime? get endedAtDateTime {
    if (endedAt == null) return null;
    return DateTime.parse(endedAt!);
  }

  String get displayStatus {
    switch (status) {
      case 'starting':
        return 'Démarrage...';
      case 'active':
        return 'En cours';
      case 'ended':
        return 'Terminé';
      case 'cancelled':
        return 'Annulé';
      default:
        return status;
    }
  }

  String get displayDuration {
    if (duration == null) return '--:--';
    final hours = duration! ~/ 3600;
    final minutes = (duration! % 3600) ~/ 60;
    final seconds = duration! % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaVideoCall &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SwaVideoCall{id: $id, propertyTitle: $propertyTitle, status: $status}';
  }
}
