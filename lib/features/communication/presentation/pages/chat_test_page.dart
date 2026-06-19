import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/swa_conversation_model.dart';
import 'swa_chat_page.dart';

/// Page de test pour le chat avec toutes les fonctionnalités
class ChatTestPage extends ConsumerWidget {
  const ChatTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Chat SWA'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(Icons.chat_bubble, size: 48, color: Colors.deepPurple),
                const SizedBox(height: 8),
                const Text(
                  'Test des fonctionnalités Chat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '✅ Messages temps réel\n'
                  '✅ Envoi images/vidéos\n'
                  '✅ Partage position GPS\n'
                  '✅ Appels vidéo IDJOWLÊ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Options de test
          _buildTestCard(
            context,
            icon: Icons.chat,
            title: 'Conversation de test',
            subtitle: 'Ouvrir un chat avec toutes les fonctionnalités',
            color: Colors.blue,
            onTap: () => _openTestChat(context),
          ),
          
          _buildTestCard(
            context,
            icon: Icons.image,
            title: 'Test Envoi Image',
            subtitle: 'Galerie → Upload → Message avec image',
            color: Colors.green,
            onTap: () => _openTestChat(context, highlight: 'image'),
          ),
          
          _buildTestCard(
            context,
            icon: Icons.location_on,
            title: 'Test Localisation GPS',
            subtitle: 'Récupération position → Partage carte',
            color: Colors.orange,
            onTap: () => _openTestChat(context, highlight: 'location'),
          ),
          
          _buildTestCard(
            context,
            icon: Icons.videocam,
            title: 'Test Appel Vidéo',
            subtitle: 'IDJOWLÉ → Visite en live',
            color: Colors.red,
            onTap: () => _openTestChat(context, highlight: 'video'),
          ),
          
          const SizedBox(height: 24),
          
          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📋 Instructions de test:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildInstruction('1.', 'Tapez un message et envoyez'),
                _buildInstruction('2.', 'Cliquez sur 📎 pour joindre une image'),
                _buildInstruction('3.', 'Cliquez sur 📍 pour partager votre position'),
                _buildInstruction('4.', 'Cliquez sur 📹 pour démarrer un appel vidéo'),
                const SizedBox(height: 8),
                Text(
                  'Note: Les messages apparaissent en temps réel via WebSocket',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildInstruction(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void _openTestChat(BuildContext context, {String? highlight}) {
    // Créer une conversation de test
    final testConversation = SwaConversation(
      id: 'test_conv_${DateTime.now().millisecondsSinceEpoch}',
      type: 'swa_property',
      participantId: 'agent_test_123',
      participantName: 'Agent Test SWA',
      lastMessage: 'Bienvenue dans la conversation de test',
      createdAt: DateTime.now().toIso8601String(),
      context: {},
      propertyId: 'prop_test_456',
      propertyTitle: 'Villa Test - Cocody',
      agentName: 'Agent Test',
      unreadCount: 0,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SwaChatPage(conversation: testConversation),
      ),
    );

    // Afficher un hint après navigation
    if (highlight != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (context.mounted) {
          String message;
          switch (highlight) {
            case 'image':
              message = '💡 Cliquez sur l\'icône 📎 en bas à gauche, puis "Photo"';
              break;
            case 'location':
              message = '💡 Cliquez sur l\'icône 📎 en bas à gauche, puis "Position"';
              break;
            case 'video':
              message = '💡 Cliquez sur l\'icône 📹 en haut à droite pour l\'appel vidéo';
              break;
            default:
              message = '';
          }
          if (message.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
            );
          }
        }
      });
    }
  }
}
