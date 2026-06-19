import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';

/// Widget pour les contrôles d'appel vidéo
class CallControls extends StatelessWidget {
  final bool isVideoCall;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isVideoOn;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onToggleVideo;
  final VoidCallback onEndCall;

  const CallControls({
    super.key,
    required this.isVideoCall,
    required this.isMuted,
    required this.isSpeakerOn,
    required this.isVideoOn,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onToggleVideo,
    required this.onEndCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceColor,
        border: Border(
          top: BorderSide(
            color: SwaTheme.dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          // Informations de l'appel
          Row(
            children: [
              Icon(
                isVideoCall ? Icons.videocam : Icons.call,
                color: SwaTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isVideoCall ? 'Appel vidéo en cours' : 'Appel audio en cours',
                style: TextStyle(
                  color: SwaTheme.textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '00:00',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Contrôles de l'appel
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Bouton mute
              _buildControlButton(
                icon: isMuted ? Icons.mic_off : Icons.mic,
                label: isMuted ? 'Désactivé' : 'Activé',
                isActive: !isMuted,
                onPressed: onToggleMute,
              ),
              
              // Bouton haut-parleur
              _buildControlButton(
                icon: isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                label: isSpeakerOn ? 'Haut-parleur' : 'Écouteur',
                isActive: isSpeakerOn,
                onPressed: onToggleSpeaker,
              ),
              
              // Bouton vidéo (seulement pour les appels vidéo)
              if (isVideoCall)
                _buildControlButton(
                  icon: isVideoOn ? Icons.videocam : Icons.videocam_off,
                  label: isVideoOn ? 'Vidéo ON' : 'Vidéo OFF',
                  isActive: isVideoOn,
                  onPressed: onToggleVideo,
                ),
              
              // Bouton terminer l'appel
              _buildControlButton(
                icon: Icons.call_end,
                label: 'Terminer',
                isActive: false,
                isEndCall: true,
                onPressed: onEndCall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onPressed,
    bool isEndCall = false,
  }) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: isEndCall 
                ? SwaTheme.errorColor 
                : isActive 
                    ? SwaTheme.primaryColor 
                    : SwaTheme.surfaceColor,
            shape: BoxShape.circle,
            border: isEndCall 
                ? null 
                : Border.all(
                    color: isActive ? SwaTheme.primaryColor : SwaTheme.dividerColor,
                    width: 2,
                  ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(
              icon,
              color: isEndCall || isActive ? Colors.white : SwaTheme.textSecondaryColor,
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isEndCall 
                ? SwaTheme.errorColor 
                : isActive 
                    ? SwaTheme.primaryColor 
                    : SwaTheme.textSecondaryColor,
            ),
        ),
      ],
    );
  }
}

/// Widget pour les contrôles d'appel simplifié (pour les appels entrants)
class IncomingCallControls extends StatelessWidget {
  final String callerName;
  final String callType;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const IncomingCallControls({
    super.key,
    required this.callerName,
    required this.callType,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar et informations
          CircleAvatar(
            radius: 40,
            backgroundColor: SwaTheme.primaryColor.withOpacity(0.2),
            child: Icon(
              callType == 'video' ? Icons.videocam : Icons.call,
              color: SwaTheme.primaryColor,
              size: 32,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            callerName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textColor,
            ),
          ),
          
          const SizedBox(height: 4),
          
          Text(
            'Appel ${callType == 'video' ? 'vidéo' : 'audio'} entrant',
            style: TextStyle(
              fontSize: 14,
              color: SwaTheme.textSecondaryColor,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Boutons d'action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Bouton rejeter
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: SwaTheme.errorColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: SwaTheme.errorColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: onReject,
                  icon: const Icon(
                    Icons.call_end,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              
              // Bouton accepter
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: SwaTheme.primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: SwaTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: onAccept,
                  icon: Icon(
                    callType == 'video' ? Icons.videocam : Icons.call,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Texte d'aide
          Text(
            'Glissez vers le haut pour répondre',
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget pour les contrôles d'appel en attente
class WaitingCallControls extends StatelessWidget {
  final String callType;
  final VoidCallback onCancel;

  const WaitingCallControls({
    super.key,
    required this.callType,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceColor,
        border: Border(
          top: BorderSide(
            color: SwaTheme.dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          // Animation de connexion
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                callType == 'video' ? Icons.videocam : Icons.call,
                color: SwaTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Connexion en cours...',
                style: TextStyle(
                  color: SwaTheme.textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(SwaTheme.primaryColor),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Bouton annuler
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.call_end),
              label: const Text('Annuler l\'appel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.errorColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
