// 📁 features/swa/presentation/widgets/visit_controls_widget.dart
// Widget pour contrôler une visite live en cours

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/swa_idjowle_service.dart';

class VisitControlsWidget extends StatelessWidget {
  final SwaVisitSession visitSession;
  final VoidCallback onEndVisit;
  final VoidCallback onToggleVideo;
  final VoidCallback onToggleAudio;

  const VisitControlsWidget({
    super.key,
    required this.visitSession,
    required this.onEndVisit,
    required this.onToggleVideo,
    required this.onToggleAudio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(visitSession.status).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de la visite
          Row(
            children: [
              CircleAvatar(
                backgroundColor: _getStatusColor(visitSession.status),
                child: Icon(
                  _getStatusIcon(visitSession.status),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Visite ${visitSession.visitCode}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _getStatusText(visitSession.status),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getStatusColor(visitSession.status),
                      ),
                    ),
                  ],
                ),
              ),
              if (visitSession.isActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'LIVE',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Informations de la propriété
          if (visitSession.property != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visitSession.property!.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visitSession.property!.address,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // Contrôles vidéo/audio
          if (visitSession.isActive) ...[
            Text(
              'Contrôles',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onToggleVideo,
                    icon: Icon(Icons.videocam),
                    label: Text('Vidéo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onToggleAudio,
                    icon: Icon(Icons.mic),
                    label: Text('Audio'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          
          // Actions
          Row(
            children: [
              if (visitSession.isActive) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareVisit(context),
                    icon: Icon(Icons.share),
                    label: Text('Partager'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: visitSession.isActive ? onEndVisit : null,
                  icon: Icon(visitSession.isActive ? Icons.stop : Icons.info),
                  label: Text(visitSession.isActive ? 'Terminer' : 'Détails'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: visitSession.isActive ? Colors.red : null,
                    foregroundColor: visitSession.isActive ? Colors.white : null,
                  ),
                ),
              ),
            ],
          ),
          
          // Informations de temps
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Démarrée: ${_formatTime(visitSession.startedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (visitSession.endedAt != null)
                Text(
                  'Terminée: ${_formatTime(visitSession.endedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(SwaVisitStatus status) {
    switch (status) {
      case SwaVisitStatus.active:
        return Colors.green;
      case SwaVisitStatus.initiating:
        return Colors.orange;
      case SwaVisitStatus.completed:
        return Colors.blue;
      case SwaVisitStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(SwaVisitStatus status) {
    switch (status) {
      case SwaVisitStatus.active:
        return Icons.video_call;
      case SwaVisitStatus.initiating:
        return Icons.hourglass_empty;
      case SwaVisitStatus.completed:
        return Icons.check;
      case SwaVisitStatus.cancelled:
        return Icons.close;
    }
  }

  String _getStatusText(SwaVisitStatus status) {
    switch (status) {
      case SwaVisitStatus.active:
        return 'Visite en cours';
      case SwaVisitStatus.initiating:
        return 'Démarrage...';
      case SwaVisitStatus.completed:
        return 'Terminée';
      case SwaVisitStatus.cancelled:
        return 'Annulée';
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _shareVisit(BuildContext context) async {
    // Copier le code de visite dans le presse-papier
    await Clipboard.setData(ClipboardData(text: visitSession.visitCode));
    
    // Afficher confirmation
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Code ${visitSession.visitCode} copié !'),
          duration: Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Partager',
            onPressed: () {
              // Partager via système (WhatsApp, SMS, etc.)
              final shareText = 'Rejoins ma visite live SWA avec le code: ${visitSession.visitCode}';
              Share.share(shareText);
            },
          ),
        ),
      );
    }
  }
}
