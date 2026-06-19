import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'loading_themes.dart';
import 'loading_animations.dart';

/// Écran de chargement personnalisé pour SWA
class CustomLoadingScreen extends ConsumerWidget {
  final String appName;
  final String? customMessage;
  final String? customSubMessage;
  final bool showProgress;
  final double? progress;

  const CustomLoadingScreen({
    super.key,
    required this.appName,
    this.customMessage,
    this.customSubMessage,
    this.showProgress = false,
    this.progress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = LoadingThemes.getThemeForApp(appName);
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.backgroundColor,
              theme.backgroundColor.withOpacity(0.8),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animation principale
            _buildMainAnimation(theme, screenSize),
            
            const SizedBox(height: 40),
            
            // Messages
            _buildMessages(theme),
            
            const SizedBox(height: 30),
            
            // Barre de progression (optionnelle)
            if (showProgress) _buildProgressBar(theme),
            
            const SizedBox(height: 20),
            
            // Indicateur de chargement standard
            _buildStandardLoader(theme),
          ],
        ),
      ),
    );
  }

  /// Animation principale
  Widget _buildMainAnimation(LoadingTheme theme, Size screenSize) {
    final animationSize = screenSize.width * 0.25;
    
    return Container(
      width: animationSize + 40,
      height: animationSize + 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primaryColor.withOpacity(0.1),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.2),
          width: 2,
        ),
      ),
      child: Center(
        child: LoadingAnimations.getAnimation(
          theme: theme,
          size: animationSize,
        ),
      ),
    );
  }

  /// Messages de chargement
  Widget _buildMessages(LoadingTheme theme) {
    return Column(
      children: [
        // Message principal
        Text(
          customMessage ?? theme.message,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: theme.textColor,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 12),
        
        // Message secondaire
        Text(
          customSubMessage ?? theme.subMessage,
          style: TextStyle(
            fontSize: 16,
            color: theme.textColor.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Barre de progression
  Widget _buildProgressBar(LoadingTheme theme) {
    return Container(
      width: 200,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: theme.primaryColor.withOpacity(0.2),
      ),
      child: Stack(
        children: [
          Container(
            width: 200 * (progress ?? 0.0),
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(
                colors: [theme.primaryColor, theme.secondaryColor],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Indicateur de chargement standard
  Widget _buildStandardLoader(LoadingTheme theme) {
    return SizedBox(
      width: 30,
      height: 30,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
        strokeWidth: 3,
      ),
    );
  }
}

/// Widget de chargement compact pour les pages
class CompactLoadingWidget extends StatelessWidget {
  final String appName;
  final String? message;
  final double size;

  const CompactLoadingWidget({
    super.key,
    required this.appName,
    this.message,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    final theme = LoadingThemes.getThemeForApp(appName);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LoadingAnimations.getAnimation(
          theme: theme,
          size: size,
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: TextStyle(
              color: theme.textColor,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Widget de chargement avec overlay
class LoadingOverlay extends StatelessWidget {
  final String appName;
  final String? message;
  final bool isVisible;

  const LoadingOverlay({
    super.key,
    required this.appName,
    this.message,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    final theme = LoadingThemes.getThemeForApp(appName);

    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimations.getAnimation(
                theme: theme,
                size: 60,
              ),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(
                  message!,
                  style: TextStyle(
                    color: theme.textColor,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
