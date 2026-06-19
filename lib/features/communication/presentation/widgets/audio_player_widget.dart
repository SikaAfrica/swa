import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';

/// Widget lecteur audio professionnel avec barre de progression
class AudioPlayerWidget extends StatefulWidget {
  final String? audioUrl;
  final Duration duration;
  final bool isFromMe;

  const AudioPlayerWidget({
    super.key,
    this.audioUrl,
    required this.duration,
    required this.isFromMe,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> with TickerProviderStateMixin {
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _totalDuration = widget.duration;
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_isPlaying) {
      setState(() => _isPlaying = false);
      _timer?.cancel();
      _pulseController.stop();
    } else {
      setState(() => _isPlaying = true);
      _startProgress();
      _pulseController.repeat(reverse: true);
    }
  }

  void _startProgress() {
    // Si pas de durée, on simule une progression de 3 secondes pour la démo
    final effectiveDuration = _totalDuration.inMilliseconds > 0 
        ? _totalDuration 
        : const Duration(seconds: 3);
    
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isPlaying || !mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _currentPosition += const Duration(milliseconds: 100);
        if (_currentPosition >= effectiveDuration) {
          _currentPosition = Duration.zero;
          _isPlaying = false;
          _pulseController.stop();
          timer.cancel();
        }
      });
    });
  }

  void _seekTo(double value) {
    setState(() {
      _currentPosition = Duration(
        milliseconds: (value * _totalDuration.inMilliseconds).round(),
      );
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  double get _progress {
    final effectiveTotal = _effectiveTotalDuration;
    if (effectiveTotal.inMilliseconds == 0) return 0;
    return _currentPosition.inMilliseconds / effectiveTotal.inMilliseconds;
  }

  Duration get _remainingTime {
    return _effectiveTotalDuration - _currentPosition;
  }

  Duration get _effectiveTotalDuration {
    // Si pas de durée définie, utiliser 3 secondes pour la démo
    return _totalDuration.inMilliseconds > 0 
        ? _totalDuration 
        : const Duration(seconds: 3);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlay,
      child: Container(
        width: 180,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ligne avec icône à gauche, durée au centre, bouton lecture à droite
            Row(
              children: [
                // Icône voix animée avec pulsation (à gauche)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isPlaying 
                          ? 1.0 + (_pulseController.value * 0.3)
                          : 1.0,
                      child: Icon(
                        Icons.record_voice_over,
                        size: 18,
                        color: widget.isFromMe 
                            ? (_isPlaying 
                                ? Colors.white.withOpacity(0.6 + (_pulseController.value * 0.4))
                                : Colors.white)
                            : SwaTheme.primaryColor,
                      ),
                    );
                  },
                ),
                
                const Spacer(),
                
                // Durée restante (au centre)
                Text(
                  _formatDuration(_remainingTime),
                  style: TextStyle(
                    color: widget.isFromMe ? Colors.white : SwaTheme.textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
                const Spacer(),
                
                // Bouton play/pause (à droite)
                Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 20,
                  color: widget.isFromMe ? Colors.white : SwaTheme.primaryColor,
                ),
              ],
            ),
            
            // Barre de progression - visible seulement pendant la lecture
            if (_isPlaying || _currentPosition > Duration.zero) ...[
              const SizedBox(height: 4),
              Container(
                height: 2,
                decoration: BoxDecoration(
                  color: (widget.isFromMe ? Colors.white : SwaTheme.textColor)
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(1),
                ),
                child: Stack(
                  children: [
                    // Barre de progression remplie
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.isFromMe ? Colors.white : SwaTheme.primaryColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
