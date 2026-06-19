import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../data/models/swa_conversation_model.dart';
import 'audio_player_widget.dart';

/// Widget pour afficher une bulle de message
class MessageBubble extends StatelessWidget {
  final SwaMessage message;
  final bool isFromMe;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isFromMe,
  });

  /// Parser la durée depuis un format "mm:ss"
  Duration _parseDuration(String? durationStr) {
    if (durationStr == null || durationStr.isEmpty) return Duration.zero;
    try {
      final parts = durationStr.split(':');
      if (parts.length == 2) {
        final minutes = int.parse(parts[0]);
        final seconds = int.parse(parts[1]);
        return Duration(minutes: minutes, seconds: seconds);
      }
    } catch (e) {
      // Ignorer l'erreur et retourner zero
    }
    return Duration.zero;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isFromMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isFromMe) ...[
            // Avatar du sender
            CircleAvatar(
              radius: 16,
              backgroundColor: SwaTheme.primaryColor.withOpacity(0.2),
              child: Text(
                message.senderName.isNotEmpty ? message.senderName[0].toUpperCase() : '?',
                style: TextStyle(
                  color: SwaTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          // Bulle de message
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isFromMe ? SwaTheme.primaryColor : SwaTheme.surfaceColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isFromMe ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isFromMe ? const Radius.circular(4) : const Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom du sender (seulement pour les messages des autres)
                  if (!isFromMe)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        message.senderName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isFromMe ? Colors.white.withOpacity(0.8) : SwaTheme.textSecondaryColor,
                        ),
                      ),
                    ),
                  
                  // Contenu du message
                  _buildMessageContent(),
                  
                  // Heure du message
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      message.displayTime,
                      style: TextStyle(
                        fontSize: 10,
                        color: isFromMe ? Colors.white.withOpacity(0.7) : SwaTheme.textSecondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          if (isFromMe) ...[
            const SizedBox(width: 8),
            // Status de lecture
            Icon(
              message.isRead ? Icons.done_all : Icons.done,
              size: 16,
              color: isFromMe ? Colors.white.withOpacity(0.7) : SwaTheme.textSecondaryColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContent() {
    switch (message.messageType) {
      case 'text':
        return Text(
          message.content,
          style: TextStyle(
            color: isFromMe ? Colors.white : SwaTheme.textColor,
            fontSize: 14,
          ),
        );
      
      case 'image':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📷 Image',
              style: TextStyle(
                color: isFromMe ? Colors.white : SwaTheme.textColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
            if (message.content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  message.content,
                  style: TextStyle(
                    color: isFromMe ? Colors.white : SwaTheme.textColor,
                    fontSize: 14,
                  ),
                ),
              ),
            if (message.hasMedia)
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.withOpacity(0.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: message.mediaUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.withOpacity(0.3),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey.withOpacity(0.3),
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
              ),
          ],
        );
      
      case 'video':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🎥 Vidéo',
              style: TextStyle(
                color: isFromMe ? Colors.white : SwaTheme.textColor,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
            if (message.content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  message.content,
                  style: TextStyle(
                    color: isFromMe ? Colors.white : SwaTheme.textColor,
                    fontSize: 14,
                  ),
                ),
              ),
            if (message.hasMedia)
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.black.withOpacity(0.1),
                ),
                child: const Center(
                  child: Icon(
                    Icons.play_circle_outline,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
      
      case 'audio':
        return AudioPlayerWidget(
          audioUrl: message.mediaUrl,
          duration: _parseDuration(message.content),
          isFromMe: isFromMe,
        );
      
      case 'file':
        return Row(
          children: [
            Icon(
              Icons.attach_file,
              size: 20,
              color: isFromMe ? Colors.white : SwaTheme.primaryColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content.isEmpty ? 'Fichier joint' : message.content,
                    style: TextStyle(
                      color: isFromMe ? Colors.white : SwaTheme.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Taille: 2.3 MB',
                    style: TextStyle(
                      color: isFromMe ? Colors.white.withOpacity(0.7) : SwaTheme.textSecondaryColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.download,
              size: 20,
              color: isFromMe ? Colors.white : SwaTheme.primaryColor,
            ),
          ],
        );
      
      case 'location':
        return _buildLocationContent();
      
      default:
        return Text(
          message.content,
          style: TextStyle(
            color: isFromMe ? Colors.white : SwaTheme.textColor,
            fontSize: 14,
          ),
        );
    }
  }

  Widget _buildLocationContent() {
    // Parse les coordonnées depuis le content (format: "lat,lng|adresse" ou juste "adresse")
    final parts = message.content.split('|');
    final coords = parts.length > 1 ? parts[0].split(',') : [];
    final address = parts.isNotEmpty ? parts.last : message.content;
    
    double? lat, lng;
    if (coords.length == 2) {
      lat = double.tryParse(coords[0].trim());
      lng = double.tryParse(coords[1].trim());
    }
    
    // Utiliser OpenStreetMap (gratuit) - carte 200x120 pour format rectangle
    final mapUrl = (lat != null && lng != null)
        ? 'https://staticmap.openstreetmap.de/staticmap.php?center=$lat,$lng&zoom=15&size=200x120&markers=$lat,$lng,red-pushpin'
        : 'https://staticmap.openstreetmap.de/staticmap.php?center=5.36,-4.01&zoom=12&size=200x120';
    
    // URL pour ouvrir dans l'app Maps
    final openUrl = (lat != null && lng != null)
      ? Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng')
      : Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}');

    return GestureDetector(
      onTap: () async {
        if (await canLaunchUrl(openUrl)) {
          await launchUrl(openUrl, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        width: 200,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isFromMe ? SwaTheme.primaryColor : Colors.grey[200],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Carte en fond plein écran
            Image.network(
              mapUrl,
              fit: BoxFit.cover,
              width: 200,
              height: 120,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey.withOpacity(0.3),
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                );
              },
              errorBuilder: (context, url, error) => Container(
                color: Colors.grey.withOpacity(0.3),
                child: const Center(child: Icon(Icons.map, size: 40)),
              ),
            ),
            // Overlay sombre en bas
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Position partagée',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (address.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          address,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
