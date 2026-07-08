// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swa_conversation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SwaConversation _$SwaConversationFromJson(Map<String, dynamic> json) =>
    SwaConversation(
      id: json['id'] as String,
      participantId: json['participantId'] as String,
      participantName: json['participantName'] as String,
      lastMessage: json['lastMessage'] as String,
      createdAt: json['createdAt'] as String,
      type: json['type'] as String,
      context: json['context'] as Map<String, dynamic>,
      isRead: json['isRead'] as bool? ?? false,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      lastMessageTime: json['lastMessageTime'] as String?,
      propertyId: json['propertyId'] as String?,
      propertyTitle: json['propertyTitle'] as String?,
      propertyPrice: json['propertyPrice'] as String?,
      propertyImage: json['propertyImage'] as String?,
      marketItemId: json['marketItemId'] as String?,
      marketItemTitle: json['marketItemTitle'] as String?,
      marketItemPrice: json['marketItemPrice'] as String?,
      marketItemImage: json['marketItemImage'] as String?,
      visitId: json['visitId'] as String?,
      agentId: json['agentId'] as String?,
      agentName: json['agentName'] as String?,
    );

Map<String, dynamic> _$SwaConversationToJson(SwaConversation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'participantId': instance.participantId,
      'participantName': instance.participantName,
      'lastMessage': instance.lastMessage,
      'createdAt': instance.createdAt,
      'type': instance.type,
      'context': instance.context,
      'isRead': instance.isRead,
      'unreadCount': instance.unreadCount,
      'lastMessageTime': instance.lastMessageTime,
      'propertyId': instance.propertyId,
      'propertyTitle': instance.propertyTitle,
      'propertyPrice': instance.propertyPrice,
      'propertyImage': instance.propertyImage,
      'marketItemId': instance.marketItemId,
      'marketItemTitle': instance.marketItemTitle,
      'marketItemPrice': instance.marketItemPrice,
      'marketItemImage': instance.marketItemImage,
      'visitId': instance.visitId,
      'agentId': instance.agentId,
      'agentName': instance.agentName,
    };

SwaMessage _$SwaMessageFromJson(Map<String, dynamic> json) => SwaMessage(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      content: json['content'] as String,
      messageType: json['messageType'] as String,
      createdAt: json['createdAt'] as String,
      isRead: json['isRead'] as bool? ?? false,
      mediaUrl: json['mediaUrl'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SwaMessageToJson(SwaMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversationId': instance.conversationId,
      'senderId': instance.senderId,
      'senderName': instance.senderName,
      'content': instance.content,
      'messageType': instance.messageType,
      'createdAt': instance.createdAt,
      'isRead': instance.isRead,
      'mediaUrl': instance.mediaUrl,
      'metadata': instance.metadata,
    };

SwaVideoCall _$SwaVideoCallFromJson(Map<String, dynamic> json) => SwaVideoCall(
      id: json['id'] as String,
      propertyId: json['propertyId'] as String,
      propertyTitle: json['propertyTitle'] as String,
      agentId: json['agentId'] as String,
      agentName: json['agentName'] as String,
      clientId: json['clientId'] as String,
      clientName: json['clientName'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] as String,
      startedAt: json['startedAt'] as String?,
      endedAt: json['endedAt'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      callUrl: json['callUrl'] as String?,
      visitCode: json['visitCode'] as String?,
    );

Map<String, dynamic> _$SwaVideoCallToJson(SwaVideoCall instance) =>
    <String, dynamic>{
      'id': instance.id,
      'propertyId': instance.propertyId,
      'propertyTitle': instance.propertyTitle,
      'agentId': instance.agentId,
      'agentName': instance.agentName,
      'clientId': instance.clientId,
      'clientName': instance.clientName,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'startedAt': instance.startedAt,
      'endedAt': instance.endedAt,
      'duration': instance.duration,
      'callUrl': instance.callUrl,
      'visitCode': instance.visitCode,
    };
