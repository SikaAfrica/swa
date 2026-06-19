// Test unitaires pour SwaChatRepository
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:swa/features/communication/data/repositories/swa_chat_repository.dart';
import 'package:swa/features/communication/data/models/swa_message_model.dart';
import 'package:swa/features/communication/data/models/swa_conversation_model.dart';

// Mock classes
class MockDio extends Mock implements Dio {}
class MockResponse extends Mock implements Response {}

void main() {
  late SwaChatRepository repository;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    repository = SwaChatRepository(dio: mockDio);
  });

  group('SwaChatRepository', () {
    const conversationId = 'conv_test_123';
    const userId = 'user_test_456';
    const token = 'test_token_789';

    group('getConversations', () {
      test('returns list of conversations on success', () async {
        // Arrange
        final mockData = {
          'conversations': [
            {
              'id': 'conv_1',
              'type': 'direct',
              'participant_id': 'user_1',
              'participant_name': 'Agent Test',
              'last_message': 'Hello',
              'created_at': '2024-01-15T10:00:00Z',
              'context': {},
              'unread_count': 2,
            },
            {
              'id': 'conv_2',
              'type': 'property',
              'participant_id': 'user_2',
              'participant_name': 'Client Test',
              'last_message': 'Merci',
              'created_at': '2024-01-14T15:30:00Z',
              'context': {'property_id': 'prop_123'},
              'unread_count': 0,
            },
          ]
        };

        when(() => mockDio.get('/swa/conversations', queryParameters: any(named: 'queryParameters')))
            .thenAnswer((_) async => Response(
                  data: mockData,
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/swa/conversations'),
                ));

        // Act
        final result = await repository.getConversations(userId: userId);

        // Assert
        expect(result, isA<List<SwaConversation>>());
        expect(result.length, 2);
        expect(result[0].id, 'conv_1');
        expect(result[0].participantName, 'Agent Test');
        expect(result[0].unreadCount, 2);
      });

      test('returns empty list when no conversations', () async {
        // Arrange
        when(() => mockDio.get('/swa/conversations', queryParameters: any(named: 'queryParameters')))
            .thenAnswer((_) async => Response(
                  data: {'conversations': []},
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/swa/conversations'),
                ));

        // Act
        final result = await repository.getConversations(userId: userId);

        // Assert
        expect(result, isEmpty);
      });

      test('throws exception on error', () async {
        // Arrange
        when(() => mockDio.get('/swa/conversations', queryParameters: any(named: 'queryParameters')))
            .thenThrow(DioException(
              requestOptions: RequestOptions(path: '/swa/conversations'),
              error: 'Network error',
            ));

        // Act & Assert
        expect(
          () => repository.getConversations(userId: userId),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('getMessages', () {
      test('returns list of messages on success', () async {
        // Arrange
        final mockData = {
          'messages': [
            {
              'id': 'msg_1',
              'conversation_id': conversationId,
              'sender_id': 'user_1',
              'sender_name': 'Agent',
              'content': 'Bonjour',
              'type': 'text',
              'created_at': '2024-01-15T10:00:00Z',
              'is_read': true,
            },
            {
              'id': 'msg_2',
              'conversation_id': conversationId,
              'sender_id': 'user_2',
              'sender_name': 'Client',
              'content': 'Bonjour, je suis intéressé',
              'type': 'text',
              'created_at': '2024-01-15T10:05:00Z',
              'is_read': false,
            },
          ]
        };

        when(() => mockDio.get('/idjowle/conversations/$conversationId/messages'))
            .thenAnswer((_) async => Response(
                  data: mockData,
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages'),
                ));

        // Act
        final result = await repository.getMessages(conversationId);

        // Assert
        expect(result, isA<List<SwaMessage>>());
        expect(result.length, 2);
        expect(result[0].content, 'Bonjour');
        expect(result[0].isRead, true);
        expect(result[1].isRead, false);
      });

      test('handles media messages', () async {
        // Arrange
        final mockData = {
          'messages': [
            {
              'id': 'msg_image',
              'conversation_id': conversationId,
              'sender_id': 'user_1',
              'sender_name': 'Agent',
              'content': 'Voici la photo',
              'type': 'image',
              'media_url': 'https://example.com/image.jpg',
              'created_at': '2024-01-15T10:00:00Z',
              'is_read': true,
            },
          ]
        };

        when(() => mockDio.get('/idjowle/conversations/$conversationId/messages'))
            .thenAnswer((_) async => Response(
                  data: mockData,
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages'),
                ));

        // Act
        final result = await repository.getMessages(conversationId);

        // Assert
        expect(result.first.messageType, 'image');
        expect(result.first.mediaUrl, 'https://example.com/image.jpg');
      });
    });

    group('sendMessage', () {
      test('sends text message successfully', () async {
        // Arrange
        const content = 'Test message';
        final mockResponse = {
          'message': {
            'id': 'msg_new',
            'conversation_id': conversationId,
            'sender_id': userId,
            'sender_name': 'Test User',
            'content': content,
            'type': 'text',
            'created_at': '2024-01-15T11:00:00Z',
            'is_read': false,
          }
        };

        when(() => mockDio.post(
          '/idjowle/conversations/$conversationId/messages',
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response(
          data: mockResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages'),
        ));

        // Act
        final result = await repository.sendMessage(
          conversationId: conversationId,
          content: content,
          type: 'text',
        );

        // Assert
        expect(result, isNotNull);
        expect(result!.content, content);
        expect(result.messageType, 'text');
      });

      test('sends image message with media_url', () async {
        // Arrange
        const content = 'Image partagée';
        const mediaUrl = 'https://example.com/uploaded.jpg';
        
        final mockResponse = {
          'message': {
            'id': 'msg_image',
            'conversation_id': conversationId,
            'sender_id': userId,
            'content': content,
            'type': 'image',
            'media_url': mediaUrl,
            'created_at': '2024-01-15T11:00:00Z',
          }
        };

        when(() => mockDio.post(
          '/idjowle/conversations/$conversationId/messages',
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response(
          data: mockResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages'),
        ));

        // Act
        final result = await repository.sendMessage(
          conversationId: conversationId,
          content: content,
          type: 'image',
          mediaUrl: mediaUrl,
        );

        // Assert
        expect(result!.messageType, 'image');
        expect(result.mediaUrl, mediaUrl);
      });

      test('throws exception on send failure', () async {
        // Arrange
        when(() => mockDio.post(
          '/idjowle/conversations/$conversationId/messages',
          data: any(named: 'data'),
        )).thenThrow(DioException(
          requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages'),
          error: 'Network error',
        ));

        // Act & Assert
        expect(
          () => repository.sendMessage(
            conversationId: conversationId,
            content: 'Test',
            type: 'text',
          ),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('markAsRead', () {
      test('marks messages as read successfully', () async {
        // Arrange
        when(() => mockDio.post(
          '/idjowle/conversations/$conversationId/messages/mark-read',
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response(
          data: {'success': true},
          statusCode: 200,
          requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages/mark-read'),
        ));

        // Act
        final result = await repository.markAsRead(conversationId, userId);

        // Assert
        expect(result, true);
      });

      test('handles error gracefully', () async {
        // Arrange
        when(() => mockDio.post(
          '/idjowle/conversations/$conversationId/messages/mark-read',
          data: any(named: 'data'),
        )).thenThrow(DioException(
          requestOptions: RequestOptions(path: '/idjowle/conversations/$conversationId/messages/mark-read'),
        ));

        // Act
        final result = await repository.markAsRead(conversationId, userId);

        // Assert
        expect(result, false);
      });
    });

    group('createConversation', () {
      test('creates conversation successfully', () async {
        // Arrange
        final mockResponse = {
          'conversation': {
            'id': 'new_conv_id',
            'type': 'direct',
            'participant_id': 'other_user',
            'participant_name': 'New Contact',
            'created_at': '2024-01-15T12:00:00Z',
          }
        };

        when(() => mockDio.post(
          '/swa/conversations',
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response(
          data: mockResponse,
          statusCode: 201,
          requestOptions: RequestOptions(path: '/swa/conversations'),
        ));

        // Act
        final result = await repository.createConversation(
          participantId: 'other_user',
          type: 'direct',
        );

        // Assert
        expect(result, isNotNull);
        expect(result!.id, 'new_conv_id');
      });
    });

    group('uploadMedia', () {
      test('uploads image file successfully', () async {
        // Arrange
        final mockResponse = {
          'url': 'https://storage.sika.app/uploads/image_123.jpg',
          'filename': 'image_123.jpg',
        };

        when(() => mockDio.post(
          '/swa/upload',
          data: any(named: 'data'),
        )).thenAnswer((_) async => Response(
          data: mockResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/swa/upload'),
        ));

        // Act
        // Note: Dans un vrai test, on utiliserait un vrai fichier
        // Ici on simule juste la réponse
        final result = await repository.uploadMedia(
          filePath: '/test/image.jpg',
          conversationId: conversationId,
        );

        // Assert
        expect(result, 'https://storage.sika.app/uploads/image_123.jpg');
      });
    });
  });
}
