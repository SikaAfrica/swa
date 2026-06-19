/// Entité de conversation SWA
class SwaConversationEntity {
  final String id;
  final String participantId;
  final String participantName;
  final String lastMessage;
  final DateTime createdAt;
  final String type;
  final Map<String, dynamic> context;
  final bool isRead;
  final int unreadCount;
  final DateTime? lastMessageTime;
  final String? propertyId;
  final String? propertyTitle;
  final String? visitId;
  final String? agentId;
  final String? agentName;

  const SwaConversationEntity({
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
    this.visitId,
    this.agentId,
    this.agentName,
  });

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwaConversationEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Entité de message SWA
class SwaMessageEntity {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String content;
  final String messageType;
  final DateTime createdAt;
  final bool isRead;
  final String? mediaUrl;
  final Map<String, dynamic>? metadata;

  const SwaMessageEntity({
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

  /// Getters pour l'affichage
  bool get isFromMe => false; // À implémenter avec l'ID utilisateur courant

  bool get hasMedia => mediaUrl != null;

  bool get isTextMessage => messageType == 'text';

  bool get isImageMessage => messageType == 'image';

  bool get isVideoMessage => messageType == 'video';

  bool get isAudioMessage => messageType == 'audio';

  bool get isFileMessage => messageType == 'file';

  /// Obtenir le format d'heure pour l'affichage
  String get displayTime {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) {
      return 'À l\'instant';
    } else if (diff.inHours < 1) {
      return 'Il y a ${diff.inMinutes} min';
    } else if (diff.inDays < 1) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays}j';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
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
      other is SwaMessageEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Entité d'appel vidéo SWA
class SwaVideoCallEntity {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String agentId;
  final String agentName;
  final String clientId;
  final String clientName;
  final String status;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? duration;
  final String? callUrl;
  final String? visitCode;

  const SwaVideoCallEntity({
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

  /// Getters pour l'affichage
  bool get isActive => status == 'active' || status == 'starting';

  bool get isEnded => status == 'ended' || status == 'cancelled';

  bool get canJoin => status == 'active' && callUrl != null;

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
      other is SwaVideoCallEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
