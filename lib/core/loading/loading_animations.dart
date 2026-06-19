import 'package:flutter/material.dart';
import 'loading_themes.dart';

/// Animations de chargement pour SWA
class LoadingAnimations {
  /// Animation d'échelle (SWA)
  static Widget scale({
    required LoadingTheme theme,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primaryColor,
      ),
      child: Icon(
        theme.icon,
        color: Colors.white,
        size: size * 0.4,
      ),
    );
  }

  /// Obtenir l'animation selon le type
  static Widget getAnimation({
    required LoadingTheme theme,
    required double size,
  }) {
    return scale(theme: theme, size: size);
  }
}
