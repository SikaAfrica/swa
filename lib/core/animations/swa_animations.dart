// Animations et transitions SWA Premium
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../theme/swa_theme.dart';

class SwaAnimations {
  // === DURÉES D'ANIMATION (depuis SwaTheme) ===
  static const Duration fast = SwaTheme.durationFast;
  static const Duration normal = SwaTheme.durationNormal;
  static const Duration slow = SwaTheme.durationSlow;
  static const Duration slower = SwaTheme.durationSlower;

  // === TRANSITIONS DE PAGE ===
  static Route<T> slideTransition<T>({
    required Widget page,
    Offset begin = const Offset(1.0, 0.0),
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseInOut,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(begin: begin, end: Offset.zero).chain(
          CurveTween(curve: curve),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: duration,
      reverseTransitionDuration: duration,
    );
  }

  static Route<T> fadeTransition<T>({
    required Widget page,
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseInOut,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: duration,
      reverseTransitionDuration: duration,
    );
  }

  static Route<T> scaleTransition<T>({
    required Widget page,
    Duration duration = slow,
    Curve curve = SwaTheme.curveBounce,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(
            begin: 0.85,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: curve,
          )),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: duration,
      reverseTransitionDuration: duration,
    );
  }

  // SharedAxisTransition nécessite le package animations externe, désactivé pour l'instant
  // Utilisez slideTransition à la place

  // === ANIMATIONS DE WIDGET ===
  static Widget fadeIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseIn,
    double beginOpacity = 0.0,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: beginOpacity, end: 1.0),
      curve: curve,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      child: child,
    );
  }

  static Widget slideInFromBottom({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseOut,
    double offset = 30.0,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: Offset(0.0, offset / 100),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: Opacity(
            opacity: 1 - value.distance.abs() * 2,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  static Widget slideInFromRight({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseOut,
    double offset = 30.0,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: Offset(offset / 100, 0.0),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: Opacity(
            opacity: 1 - value.distance.abs() * 2,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  static Widget slideInFromLeft({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveEaseOut,
    double offset = 30.0,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: Offset(-offset / 100, 0.0),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: Opacity(
            opacity: 1 - value.distance.abs() * 2,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  static Widget scaleIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveBounce,
    double beginScale = 0.85,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: beginScale, end: 1.0),
      curve: curve,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // === ANIMATIONS DE LISTE ===
  static Widget staggeredList({
    required List<Widget> children,
    Duration staggerDelay = const Duration(milliseconds: 80),
    Duration itemDuration = const Duration(milliseconds: 300),
    Axis axis = Axis.vertical,
  }) {
    if (axis == Axis.vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          
          return TweenAnimationBuilder<double>(
            duration: Duration(
              milliseconds: itemDuration.inMilliseconds + (index * staggerDelay.inMilliseconds),
            ),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: SwaTheme.curveEaseOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: child,
          );
        }).toList(),
      );
    } else {
      return Row(
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          
          return TweenAnimationBuilder<double>(
            duration: Duration(
              milliseconds: itemDuration.inMilliseconds + (index * staggerDelay.inMilliseconds),
            ),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: SwaTheme.curveEaseOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(20 * (1 - value), 0),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: child,
          );
        }).toList(),
      );
    }
  }

  // === ANIMATIONS DE BOUTON ===
  static Widget pressableButton({
    required Widget child,
    required VoidCallback onPressed,
    Duration duration = fast,
    double pressScale = 0.95,
  }) {
    return _PressableButton(
      onPressed: onPressed,
      duration: duration,
      pressScale: pressScale,
      child: child,
    );
  }

  // === ANIMATIONS DE CHARGEMENT ===
  static Widget shimmer({
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return _Shimmer(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: child,
    );
  }

  // === ANIMATIONS DE CARTE ===
  static Widget hoverableCard({
    required Widget child,
    Duration duration = fast,
    double hoverScale = 1.02,
    double elevation = 8.0,
    VoidCallback? onTap,
  }) {
    return _HoverableCard(
      duration: duration,
      hoverScale: hoverScale,
      elevation: elevation,
      onTap: onTap,
      child: child,
    );
  }

  // === ANIMATIONS DE PROGRESS ===
  static Widget progressIndicator({
    required double progress,
    Duration duration = normal,
    Color? color,
    double? height,
    BorderRadius? borderRadius,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0.0, end: progress.clamp(0.0, 1.0)),
      curve: SwaTheme.curveEaseInOut,
      builder: (context, value, child) {
        return ClipRRect(
          borderRadius: borderRadius ?? SwaTheme.borderRadiusSmall,
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: SwaTheme.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? SwaTheme.primary,
            ),
            minHeight: height ?? 4.0,
          ),
        );
      },
    );
  }

  // === ANIMATIONS DE NOTIFICATION ===
  static Widget slideInNotification({
    required Widget child,
    Duration duration = normal,
    Curve curve = SwaTheme.curveBounce,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: const Offset(-1.0, 0.0),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: Opacity(
            opacity: 1 - value.distance.abs(),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // === ANIMATIONS DE RECHERCHE ===
  static Widget searchAnimation({
    required Widget child,
    bool isSearching = false,
    Duration duration = normal,
  }) {
    return AnimatedContainer(
      duration: duration,
      curve: SwaTheme.curveEaseInOut,
      transform: Matrix4.identity()
        ..scale(isSearching ? 1.02 : 1.0),
      decoration: BoxDecoration(
        borderRadius: SwaTheme.borderRadius,
        boxShadow: isSearching ? SwaTheme.elevatedShadow : SwaTheme.subtleShadow,
      ),
      child: child,
    );
  }

  // === ANIMATIONS DE FAVORIS ===
  static Widget favoriteAnimation({
    required Widget child,
    bool isFavorite = false,
    Duration duration = fast,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(
        begin: isFavorite ? 1.3 : 1.0,
        end: 1.0,
      ),
      curve: SwaTheme.curveBounce,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // === ANIMATION DE PULSATION ===
  static Widget pulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1500),
    double minScale = 0.95,
    double maxScale = 1.05,
  }) {
    return _PulseAnimation(
      duration: duration,
      minScale: minScale,
      maxScale: maxScale,
      child: child,
    );
  }

  // === ANIMATION DE ROTATION ===
  static Widget rotate({
    required Widget child,
    Duration duration = const Duration(seconds: 2),
    double turns = 1.0,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0, end: turns),
      curve: SwaTheme.curveEaseInOut,
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * 3.14159,
          child: child,
        );
      },
      child: child,
    );
  }
}

// === WIDGETS INTERNES ===

class _PressableButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Duration duration;
  final double pressScale;

  const _PressableButton({
    required this.child,
    required this.onPressed,
    required this.duration,
    required this.pressScale,
  });

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: widget.pressScale).animate(
      CurvedAnimation(parent: _controller, curve: SwaTheme.curveEaseInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onPressed();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(
            scale: _scale.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _Shimmer extends StatefulWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  const _Shimmer({
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: SwaTheme.curveEaseInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.baseColor ?? SwaTheme.border;
    final highlightColor = widget.highlightColor ?? SwaTheme.surface;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 + _animation.value, 0.0),
              end: Alignment(1.0 + _animation.value, 0.0),
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _HoverableCard extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double hoverScale;
  final double elevation;
  final VoidCallback? onTap;

  const _HoverableCard({
    required this.child,
    required this.duration,
    required this.hoverScale,
    required this.elevation,
    this.onTap,
  });

  @override
  State<_HoverableCard> createState() => _HoverableCardState();
}

class _HoverableCardState extends State<_HoverableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: widget.hoverScale).animate(
      CurvedAnimation(parent: _controller, curve: SwaTheme.curveEaseInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleEnter(PointerEnterEvent event) {
    setState(() => _isHovered = true);
    _controller.forward();
  }

  void _handleExit(PointerExitEvent event) {
    setState(() => _isHovered = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _handleEnter,
      onExit: _handleExit,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, child) {
            return Transform.scale(
              scale: _scale.value,
              child: AnimatedContainer(
                duration: widget.duration,
                curve: SwaTheme.curveEaseInOut,
                decoration: BoxDecoration(
                  borderRadius: SwaTheme.borderRadius,
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: widget.elevation,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : SwaTheme.subtleShadow,
                ),
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _PulseAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double minScale;
  final double maxScale;

  const _PulseAnimation({
    required this.child,
    required this.duration,
    required this.minScale,
    required this.maxScale,
  });

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: widget.minScale, end: widget.maxScale).animate(
      CurvedAnimation(parent: _controller, curve: SwaTheme.curveEaseInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
