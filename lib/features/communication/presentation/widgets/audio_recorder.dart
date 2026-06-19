import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cross_file/cross_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/theme/swa_theme.dart';

/// Widget pour enregistrer un message audio
class AudioRecorder extends StatefulWidget {
  final Function(XFile audioFile, Duration duration) onRecordComplete;
  final VoidCallback onCancel;

  const AudioRecorder({
    super.key,
    required this.onRecordComplete,
    required this.onCancel,
  });

  @override
  State<AudioRecorder> createState() => _AudioRecorderState();
}

class _AudioRecorderState extends State<AudioRecorder>
    with SingleTickerProviderStateMixin {
  bool _isRecording = false;
  bool _isPaused = false;
  Timer? _timer;
  Duration _duration = Duration.zero;
  String? _filePath;
  
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _animationController.repeat(reverse: true);
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    final status = await Permission.microphone.request();
    if (status.isDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission microphone requise pour enregistrer'),
          ),
        );
        widget.onCancel();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startRecording() async {
    // TODO: Implémenter l'enregistrement audio réel avec flutter_sound ou record
    // Pour l'instant on simule
    setState(() {
      _isRecording = true;
      _isPaused = false;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _duration += const Duration(seconds: 1);
      });
    });
  }

  void _pauseRecording() {
    setState(() {
      _isPaused = true;
    });
    _timer?.cancel();
  }

  void _resumeRecording() {
    setState(() {
      _isPaused = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _duration += const Duration(seconds: 1);
      });
    });
  }

  void _stopRecording() async {
    _timer?.cancel();
    
    // Créer un fichier audio (compatible web et mobile avec XFile)
    final xfile = XFile.fromData(
      Uint8List(0), // données vides pour test
      name: 'audio_${DateTime.now().millisecondsSinceEpoch}.m4a',
      mimeType: 'audio/m4a',
    );
    
    if (mounted) {
      widget.onRecordComplete(xfile, _duration);
    }
  }

  void _cancelRecording() {
    _timer?.cancel();
    widget.onCancel();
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barre de poignée
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          
          // Titre
          Text(
            _isRecording 
                ? (_isPaused ? 'Enregistrement en pause' : 'Enregistrement en cours...')
                : 'Appuyez pour enregistrer',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 32),
          
          // Durée
          Text(
            _formatDuration(_duration),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: _isPaused ? Colors.orange : (_isRecording ? Colors.red : SwaTheme.textColor),
            ),
          ),
          const SizedBox(height: 32),
          
          // Visualisation audio (ondes)
          if (_isRecording)
            Container(
              height: 60,
              margin: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  20,
                  (index) => AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 4,
                        height: _isPaused 
                            ? 20 
                            : 20 + (index % 5) * 8 * _pulseAnimation.value,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: _isPaused 
                              ? Colors.orange 
                              : Colors.red.withOpacity(0.7 + (index % 3) * 0.1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          else
            Container(
              height: 60,
              alignment: Alignment.center,
              child: Icon(
                Icons.mic,
                size: 48,
                color: SwaTheme.textSecondaryColor,
              ),
            ),
          const SizedBox(height: 40),
          
          // Boutons de contrôle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Annuler
              if (!_isRecording)
                IconButton(
                  onPressed: _cancelRecording,
                  icon: const Icon(Icons.close, color: Colors.grey),
                  iconSize: 32,
                )
              else
                IconButton(
                  onPressed: _cancelRecording,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  iconSize: 32,
                ),
              
              const SizedBox(width: 32),
              
              // Bouton principal (record / pause / stop)
              GestureDetector(
                onTap: () {
                  if (!_isRecording) {
                    _startRecording();
                  } else if (_isPaused) {
                    _resumeRecording();
                  } else {
                    _pauseRecording();
                  }
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _isRecording 
                        ? (_isPaused ? Colors.orange : Colors.red)
                        : SwaTheme.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isRecording ? Colors.red : SwaTheme.primaryColor)
                            .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording 
                        ? (_isPaused ? Icons.play_arrow : Icons.pause)
                        : Icons.mic,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              
              const SizedBox(width: 32),
              
              // Valider (visible seulement si enregistrement)
              if (_isRecording)
                IconButton(
                  onPressed: _stopRecording,
                  icon: const Icon(Icons.check, color: Colors.green),
                  iconSize: 32,
                )
              else
                const SizedBox(width: 48), // Placeholder pour alignement
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
