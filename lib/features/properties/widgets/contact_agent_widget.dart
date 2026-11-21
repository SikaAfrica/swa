// Widget de contact avec l'agent immobilier
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/agent_online_badge.dart';
import '../../../core/providers/auth_provider.dart';
import '../../auth/presentation/widgets/auth_required_bottom_sheet.dart';
import '../../communication/data/models/swa_conversation_model.dart';
import '../../communication/presentation/pages/swa_chat_page.dart';

class ContactAgentWidget extends ConsumerWidget {
  final Agent agent;
  final String propertyId;
  final String? propertyTitle;
  final String? propertyPrice;
  final String? propertyImage;

  const ContactAgentWidget({
    super.key,
    required this.agent,
    required this.propertyId,
    this.propertyTitle,
    this.propertyPrice,
    this.propertyImage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: SwaTheme.paddingMedium,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Agent Immobilier',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Informations de l'agent
          Row(
            children: [
              // Avatar cliquable
              GestureDetector(
                onTap: () => context.go('/space/${agent.id}?highlight_property_id=$propertyId'),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: SwaTheme.primary.withOpacity(0.1),
                      backgroundImage: agent.avatar != null
                          ? NetworkImage(SwaAppConfig.mediaUrl(agent.avatar!))
                          : null,
                      child: agent.avatar == null
                          ? Icon(Icons.person, size: 30, color: SwaTheme.primary)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: AgentOnlineBadge(
                        agentId: agent.id,
                        style: BadgeStyle.dot,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Détails de l'agent
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/space/${agent.id}?highlight_property_id=$propertyId'),
                      child: Text(
                        agent.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: SwaTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AgentOnlineBadge(
                      agentId: agent.id,
                      style: BadgeStyle.text,
                    ),
                    const SizedBox(height: 4),
                    if (agent.specializations.isNotEmpty) ...[
                      Text(
                        agent.specializations.join(' • '),
                        style: TextStyle(
                          fontSize: 14,
                          color: SwaTheme.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      children: [
                        Icon(
                          agent.isVerified ? Icons.verified : Icons.verified_outlined,
                          size: 16,
                          color: agent.isVerified ? SwaTheme.success : SwaTheme.textTertiary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          agent.isVerified ? 'Vérifié' : 'Non vérifié',
                          style: TextStyle(
                            fontSize: 12,
                            color: agent.isVerified ? SwaTheme.success : SwaTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${agent.totalProperties} biens',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.email_outlined, size: 16, color: SwaTheme.textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            agent.email,
                            style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Bouton principal IDJOWLE
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openIdjowleChat(context, ref),
              icon: const Icon(Icons.message_rounded, size: 18),
              label: const Text('Contacter via IDJOWLE'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Appeler en secondaire
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _makePhoneCall(context, ref, agent.phone),
              icon: const Icon(Icons.phone_outlined, size: 18),
              label: const Text('Appeler'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SwaTheme.textSecondary,
                side: BorderSide(color: SwaTheme.textSecondary.withOpacity(0.4)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(BuildContext context, WidgetRef ref, String phoneNumber) async {
    // Vérifier si l'utilisateur est authentifié
    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthRequiredBottomSheet.show(context);
      return;
    }
    
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        print('Impossible de lancer l\'appel téléphonique');
      }
    } catch (e) {
      print('Erreur lors de l\'appel: $e');
    }
  }

  Future<void> _openIdjowleChat(BuildContext context, WidgetRef ref) async {
    // Vérifier si l'utilisateur est authentifié
    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthRequiredBottomSheet.show(context);
      return;
    }

    final currentUserId = authState.user?.id;
    if (currentUserId != null && currentUserId == agent.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous ne pouvez pas contacter votre propre bien')),
      );
      return;
    }
    
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    messenger.showSnackBar(
      const SnackBar(content: Text('Ouverture de la conversation...')),
    );

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/',
        data: {
          'participant_id': agent.id,
          'brand': {
            'brandType': 'property',
            'brandId': propertyId,
            'space': 'swa',
          },
          'product': {
            'id': propertyId,
            'type': 'property',
            'title': propertyTitle,
            'image': propertyImage,
            'price': propertyPrice,
            'currency': 'XOF',
          },
        },
      );

      final convData = response.data['conversation'] as Map<String, dynamic>?;
      if (convData == null) return;

      final convId = convData['id']?.toString() ?? convData['_id']?.toString() ?? '';
      if (convId.isEmpty) return;

      final conversation = SwaConversation(
        id: convId,
        participantId: agent.id,
        participantName: agent.name,
        lastMessage: '',
        createdAt: convData['created_at']?.toString() ?? DateTime.now().toIso8601String(),
        type: 'swa_property',
        context: convData,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        propertyPrice: propertyPrice,
        propertyImage: propertyImage,
      );

      messenger.hideCurrentSnackBar();
      nav.push(
        MaterialPageRoute(builder: (_) => SwaChatPage(conversation: conversation)),
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Impossible d\'ouvrir la conversation: $e'),
          backgroundColor: SwaTheme.error,
        ),
      );
    }
  }
}