import 'package:flutter/material.dart';

/// Types d'animations de chargement
enum LoadingAnimationType {
  circularRotation,
  bounce,
  pulse,
  rotation,
  scale,
  wave,
}

/// Thème de chargement personnalisé
class LoadingTheme {
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final LoadingAnimationType animationType;
  final String message;
  final String subMessage;

  const LoadingTheme({
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.animationType,
    required this.message,
    required this.subMessage,
  });
}

/// Thèmes de chargement pour SWA
class LoadingThemes {
  // SWA - Immobilier
  static const swaTheme = LoadingTheme(
    primaryColor: Color(0xFF6B7280), // Gris
    secondaryColor: Color(0xFF9CA3AF),
    backgroundColor: Color(0xFFF9FAFB),
    textColor: Color(0xFF374151),
    icon: Icons.home,
    animationType: LoadingAnimationType.scale,
    message: 'Recherche de biens...',
    subMessage: 'Exploration du marché immobilier',
  );

  /// Obtenir le thème de chargement pour SWA
  static LoadingTheme getThemeForApp(String appName) {
    return swaTheme;
  }
}
