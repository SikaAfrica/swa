import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'loading_themes.dart';
import 'custom_loading_screen.dart';

/// Gestionnaire des écrans de chargement
class LoadingManager extends StateNotifier<LoadingState> {
  LoadingManager() : super(const LoadingState());

  /// Afficher l'écran de chargement pour une application
  void showLoading({
    required String appName,
    String? customMessage,
    String? customSubMessage,
    bool showProgress = false,
    double? progress,
  }) {
    state = LoadingState(
      isVisible: true,
      appName: appName,
      customMessage: customMessage,
      customSubMessage: customSubMessage,
      showProgress: showProgress,
      progress: progress,
    );
  }

  /// Masquer l'écran de chargement
  void hideLoading() {
    state = const LoadingState();
  }

  /// Mettre à jour le progrès
  void updateProgress(double progress) {
    if (state.isVisible) {
      state = state.copyWith(progress: progress);
    }
  }

  /// Changer le message de chargement
  void updateMessage(String message) {
    if (state.isVisible) {
      state = state.copyWith(customMessage: message);
    }
  }
}

/// État du chargement
class LoadingState {
  final bool isVisible;
  final String appName;
  final String? customMessage;
  final String? customSubMessage;
  final bool showProgress;
  final double? progress;

  const LoadingState({
    this.isVisible = false,
    this.appName = 'swa',
    this.customMessage,
    this.customSubMessage,
    this.showProgress = false,
    this.progress,
  });

  LoadingState copyWith({
    bool? isVisible,
    String? appName,
    String? customMessage,
    String? customSubMessage,
    bool? showProgress,
    double? progress,
  }) {
    return LoadingState(
      isVisible: isVisible ?? this.isVisible,
      appName: appName ?? this.appName,
      customMessage: customMessage ?? this.customMessage,
      customSubMessage: customSubMessage ?? this.customSubMessage,
      showProgress: showProgress ?? this.showProgress,
      progress: progress ?? this.progress,
    );
  }
}

/// Provider pour le gestionnaire de chargement
final loadingManagerProvider = StateNotifierProvider<LoadingManager, LoadingState>((ref) {
  return LoadingManager();
});

/// Widget wrapper pour gérer l'affichage des écrans de chargement
class LoadingWrapper extends ConsumerWidget {
  final Widget child;
  final String appName;

  const LoadingWrapper({
    super.key,
    required this.child,
    required this.appName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loadingState = ref.watch(loadingManagerProvider);

    return Stack(
      children: [
        child,
        if (loadingState.isVisible)
          CustomLoadingScreen(
            appName: loadingState.appName,
            customMessage: loadingState.customMessage,
            customSubMessage: loadingState.customSubMessage,
            showProgress: loadingState.showProgress,
            progress: loadingState.progress,
          ),
      ],
    );
  }
}

/// Extensions pour faciliter l'utilisation
extension LoadingExtensions on WidgetRef {
  void showLoading({
    required String appName,
    String? customMessage,
    String? customSubMessage,
    bool showProgress = false,
    double? progress,
  }) {
    this.read(loadingManagerProvider.notifier).showLoading(
      appName: appName,
      customMessage: customMessage,
      customSubMessage: customSubMessage,
      showProgress: showProgress,
      progress: progress,
    );
  }

  void hideLoading() {
    this.read(loadingManagerProvider.notifier).hideLoading();
  }

  void updateLoadingProgress(double progress) {
    this.read(loadingManagerProvider.notifier).updateProgress(progress);
  }

  void updateLoadingMessage(String message) {
    this.read(loadingManagerProvider.notifier).updateMessage(message);
  }
}
