import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../data/models/property_model.dart';
import '../pages/swa_visit_live_page.dart';

class IdjowleCallInterface extends ConsumerStatefulWidget {
  final SwaVisitSession visitSession;
  final SwaPropertyInfo? property;
  final VoidCallback? onEndCall;

  const IdjowleCallInterface({
    super.key,
    required this.visitSession,
    this.property,
    this.onEndCall,
  });

  @override
  ConsumerState<IdjowleCallInterface> createState() => _IdjowleCallInterfaceState();
}

class _IdjowleCallInterfaceState extends ConsumerState<IdjowleCallInterface> {
  bool _videoEnabled = true;
  bool _audioEnabled = true;
  bool _speakerEnabled = false;
  bool _showChat = false;
  bool _showPropertyInfo = false;
  bool _useFrontCamera = true; // true = frontale, false = arrière
  final TextEditingController _chatController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Zone vidéo principale
          _buildMainVideoArea(),
          
          // Overlay contrôles
          _buildControlsOverlay(),
          
          // Panel chat (optionnel)
          if (_showChat) _buildChatPanel(),
          
          // Panel info propriété (optionnel)
          if (_showPropertyInfo) _buildPropertyInfoPanel(),
        ],
      ),
    );
  }

  Widget _buildMainVideoArea() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.grey[900]!,
            Colors.black,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Placeholder vidéo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: SwaTheme.primary.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: SwaTheme.primary, width: 2),
              ),
              child: Icon(
                Icons.person,
                size: 60,
                color: SwaTheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.visitSession.visitCode,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.property?.title ?? 'Visite en cours',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            // Indicateur de qualité
            _buildQualityIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.signal_cellular_alt, color: Colors.green, size: 16),
          const SizedBox(width: 4),
          Text(
            'Connexion stable',
            style: const TextStyle(color: Colors.green, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Contrôles secondaires
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSecondaryControl(
                  icon: Icons.chat_bubble_outline,
                  label: 'Chat',
                  onTap: () => setState(() => _showChat = !_showChat),
                  isActive: _showChat,
                ),
                _buildSecondaryControl(
                  icon: Icons.info_outline,
                  label: 'Info',
                  onTap: () => setState(() => _showPropertyInfo = !_showPropertyInfo),
                  isActive: _showPropertyInfo,
                ),
                _buildSecondaryControl(
                  icon: Icons.flip_camera_ios,
                  label: 'Retourner',
                  onTap: () {
                    setState(() => _useFrontCamera = !_useFrontCamera);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_useFrontCamera ? 'Caméra frontale' : 'Caméra arrière'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Contrôles principaux
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMainControl(
                  icon: _videoEnabled ? Icons.videocam : Icons.videocam_off,
                  label: _videoEnabled ? 'Vidéo' : 'Vidéo off',
                  onTap: () => setState(() => _videoEnabled = !_videoEnabled),
                  isActive: _videoEnabled,
                  color: Colors.white,
                ),
                _buildMainControl(
                  icon: _audioEnabled ? Icons.mic : Icons.mic_off,
                  label: _audioEnabled ? 'Micro' : 'Micro off',
                  onTap: () => setState(() => _audioEnabled = !_audioEnabled),
                  isActive: _audioEnabled,
                  color: Colors.white,
                ),
                _buildMainControl(
                  icon: _speakerEnabled ? Icons.volume_up : Icons.volume_off,
                  label: _speakerEnabled ? 'Haut-parleur' : 'Silencieux',
                  onTap: () => setState(() => _speakerEnabled = !_speakerEnabled),
                  isActive: _speakerEnabled,
                  color: Colors.white,
                ),
                _buildMainControl(
                  icon: Icons.call_end,
                  label: 'Terminer',
                  onTap: _handleEndCall,
                  isActive: true,
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainControl({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isActive,
    required Color color,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isActive ? color.withOpacity(0.2) : Colors.grey.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryControl({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive ? SwaTheme.primary.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? SwaTheme.primary : Colors.grey,
                width: 1,
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildChatPanel() {
    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.9),
          border: Border(left: BorderSide(color: Colors.grey.withOpacity(0.3))),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.3))),
              ),
              child: Row(
                children: [
                  const Text(
                    'Chat',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() => _showChat = false),
                  ),
                ],
              ),
            ),
            // Messages
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _buildChatMessage(
                    msg['sender'] as String,
                    msg['message'] as String,
                    msg['isAgent'] as bool,
                  );
                },
              ),
            ),
            // Input
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.3))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Message...',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: SwaTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {
                        final message = _chatController.text.trim();
                        if (message.isNotEmpty) {
                          setState(() {
                            _messages.add({
                              'sender': 'Client',
                              'message': message,
                              'isAgent': false,
                            });
                            _chatController.clear();
                          });
                          // TODO: Envoyer le message via WebSocket IDJOWLÊ
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatMessage(String sender, String message, bool isAgent) {
    return Align(
      alignment: isAgent ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isAgent ? Colors.grey.withOpacity(0.3) : SwaTheme.primary.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sender,
              style: TextStyle(
                color: isAgent ? SwaTheme.primary : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyInfoPanel() {
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.9),
          border: Border(right: BorderSide(color: Colors.grey.withOpacity(0.3))),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.3))),
              ),
              child: Row(
                children: [
                  const Text(
                    'Propriété',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() => _showPropertyInfo = false),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: widget.property != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.property!.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow(Icons.location_on, widget.property!.address),
                          _buildInfoRow(Icons.category, widget.property!.type),
                          _buildInfoRow(Icons.attach_money, '${widget.property!.price.toStringAsFixed(0)} XOF'),
                          const SizedBox(height: 16),
                          const Text(
                            'Détails de la visite',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(Icons.qr_code, widget.visitSession.visitCode),
                          _buildInfoRow(Icons.access_time, 'Démarrée: ${_formatTime(widget.visitSession.startedAt)}'),
                          _buildInfoRow(Icons.video_call, widget.visitSession.status.name),
                        ],
                      )
                    : const Center(
                        child: Text(
                          'Aucune information disponible',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: SwaTheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _handleEndCall() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminer la visite'),
        content: const Text('Voulez-vous vraiment terminer cette visite ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              widget.onEndCall?.call();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Terminer'),
          ),
        ],
      ),
    );
  }
}
