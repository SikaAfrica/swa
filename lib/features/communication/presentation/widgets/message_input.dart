import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cross_file/cross_file.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../../../core/theme/swa_theme.dart';
import 'audio_recorder.dart';

/// Callback pour les pièces jointes sélectionnées
typedef OnAttachmentSelected = void Function(String type, File? file, String? content);

/// Widget pour la saisie de messages
class MessageInput extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final String placeholder;
  final bool showAttachment;
  final OnAttachmentSelected? onAttachmentSelected;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.placeholder = 'Tapez votre message...',
    this.showAttachment = true,
    this.onAttachmentSelected,
  });

  @override
  ConsumerState<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends ConsumerState<MessageInput> {
  bool _isComposing = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _isComposing = widget.controller.text.trim().isNotEmpty;
    });
  }

  Future<void> _sendMessage() async {
    if (widget.controller.text.trim().isEmpty) return;
    
    widget.onSend();
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: SwaTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête
            Row(
              children: [
                const Text(
                  'Partager un fichier',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Options de partage
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.start,
              children: [
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  label: 'Photo',
                  onTap: () => _selectAttachment('image'),
                ),
                _buildAttachmentOption(
                  icon: Icons.videocam,
                  label: 'Vidéo',
                  onTap: () => _selectAttachment('video'),
                ),
                _buildAttachmentOption(
                  icon: Icons.attach_file,
                  label: 'Fichier',
                  onTap: () => _selectAttachment('file'),
                ),
                _buildAttachmentOption(
                  icon: Icons.location_on,
                  label: 'Position',
                  onTap: () => _selectAttachment('location'),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: SwaTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: SwaTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectAttachment(String type) async {
    switch (type) {
      case 'image':
        await _pickImage();
        break;
      case 'video':
        await _pickVideo();
        break;
      case 'file':
        await _pickFile();
        break;
      case 'location':
        widget.onAttachmentSelected?.call('location', null, null);
        break;
    }
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked == null) return;
      
      final file = File(picked.path);
      widget.onAttachmentSelected?.call('image', file, picked.name);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur sélection image: $e')),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    try {
      final picked = await _picker.pickVideo(
        source: ImageSource.gallery,
      );
      if (picked == null) return;

      final file = File(picked.path);
      widget.onAttachmentSelected?.call('video', file, picked.name);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur sélection vidéo: $e')),
        );
      }
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.first;
      final path = picked.path;
      final name = picked.name;
      final bytes = picked.bytes;

      if (path != null) {
        final file = File(path);
        widget.onAttachmentSelected?.call('file', file, name);
      } else if (bytes != null) {
        // Sur web ou si path indisponible, on crée un fichier temporaire à partir des bytes
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/$name');
        await tempFile.writeAsBytes(bytes);
        widget.onAttachmentSelected?.call('file', tempFile, name);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur sélection fichier: $e')),
        );
      }
    }
  }

  Future<void> _showAudioRecorder() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AudioRecorder(
        onRecordComplete: (xfile, duration) {
          Navigator.of(context).pop();
          // Envoyer la durée formatée dans le content
          final durationStr = _formatDuration(duration);
          // Sur web, on passe null pour file
          widget.onAttachmentSelected?.call('audio', null, durationStr);
        },
        onCancel: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceColor,
        border: Border(
          top: BorderSide(
            color: SwaTheme.dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: SwaTheme.backgroundColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: IntrinsicHeight(
            child: TextField(
              controller: widget.controller,
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle: TextStyle(
                  color: SwaTheme.textSecondaryColor,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                isDense: true,
                // Icône + à gauche
                prefixIcon: widget.showAttachment
                    ? IconButton(
                        onPressed: _showAttachmentOptions,
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: SwaTheme.textSecondaryColor,
                          size: 24,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      )
                    : null,
                // Icône à droite : envoi si texte, micro si vide
                suffixIcon: IconButton(
                  onPressed: _isComposing ? _sendMessage : _showAudioRecorder,
                  icon: Icon(
                    _isComposing ? Icons.send : Icons.mic,
                    color: _isComposing
                        ? SwaTheme.primaryColor
                        : Colors.blue,
                    size: 24,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ),
              style: TextStyle(
                color: SwaTheme.textColor,
                fontSize: 16,
              ),
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onSubmitted: (_) {},
            ),
          ),
        ),
      ),
    );
  }
}
