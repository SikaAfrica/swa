// Animations et transitions SWA
import 'package:flutter/material.dart';

class SwaAnimations {
  // === DURÉES D'ANIMATION ===
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);

  // === TRANSITIONS DE PAGE ===
  static Route<T> slideTransition<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: normal,
    );
  }

  static Route<T> fadeTransition<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: normal,
    );
  }

  static Route<T> scaleTransition<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          )),
          child: child,
        );
      },
      transitionDuration: slow,
    );
  }

  // === ANIMATIONS DE WIDGET ===
  static Widget fadeIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = Curves.easeIn,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0.0, end: 1.0),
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
    Curve curve = Curves.easeOut,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: const Offset(0.0, 1.0),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: child,
        );
      },
      child: child,
    );
  }

  static Widget slideInFromRight({
    required Widget child,
    Duration duration = normal,
    Curve curve = Curves.easeOut,
  }) {
    return TweenAnimationBuilder<Offset>(
      duration: duration,
      tween: Tween(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ),
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: child,
        );
      },
      child: child,
    );
  }

  static Widget scaleIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = Curves.elasticOut,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0.0, end: 1.0),
      curve: curve,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // === ANIMATIONS DE LISTE ===
  static Widget staggeredList({
    required List<Widget> children,
    Duration staggerDelay = const Duration(milliseconds: 100),
    Duration itemDuration = const Duration(milliseconds: 300),
  }) {
    return Column(
      children: children.asMap().entries.map((entry) {
        final index = entry.key;
        final child = entry.value;
        
        return TweenAnimationBuilder<double>(
          duration: Duration(
            milliseconds: itemDuration.inMilliseconds + (index * staggerDelay.inMilliseconds),
          ),
          tween: Tween(begin: 0.0, end: 1.0),
          curve: Curves.easeOut,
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
  }

  // === ANIMATIONS DE BOUTON ===
  static Widget animatedButton({
    required Widget child,
    required VoidCallback onPressed,
    Duration duration = fast,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 1.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: GestureDetector(
            onTapDown: (_) {
              // Animation de pression
            },
            onTapUp: (_) {
              onPressed();
            },
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // === ANIMATIONS DE CHARGEMENT ===
  static Widget shimmer({
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor ?? Colors.grey[300]!,
            highlightColor ?? Colors.grey[100]!,
            baseColor ?? Colors.grey[300]!,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: child,
    );
  }

  // === ANIMATIONS DE CARTE ===
  static Widget cardHover({
    required Widget child,
    Duration duration = fast,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 1.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: MouseRegion(
            onEnter: (_) {
              // Animation d'entrée
            },
            onExit: (_) {
              // Animation de sortie
            },
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // === ANIMATIONS DE PROGRESS ===
  static Widget progressIndicator({
    required double progress,
    Duration duration = normal,
    Color? color,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween(begin: 0.0, end: progress),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return LinearProgressIndicator(
          value: value,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? Colors.blue,
          ),
        );
      },
    );
  }

  // === ANIMATIONS DE NOTIFICATION ===
  static Widget slideInNotification({
    required Widget child,
    Duration duration = normal,
    Curve curve = Curves.elasticOut,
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
          child: child,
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
      curve: Curves.easeInOut,
      transform: Matrix4.identity()
        ..scale(isSearching ? 1.05 : 1.0),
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
        begin: isFavorite ? 1.2 : 1.0,
        end: isFavorite ? 1.0 : 1.2,
      ),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }
}
