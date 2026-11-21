// Theme Provider pour SWA - Gestion du thème clair/sombre
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/swa_theme.dart';

enum SwaThemeMode { light, dark, system }

class ThemeState {
  final SwaThemeMode mode;
  final bool isDark;

  const ThemeState({
    required this.mode,
    required this.isDark,
  });

  ThemeState copyWith({
    SwaThemeMode? mode,
    bool? isDark,
  }) {
    return ThemeState(
      mode: mode ?? this.mode,
      isDark: isDark ?? this.isDark,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier() : super(const ThemeState(mode: SwaThemeMode.system, isDark: false)) {
    _loadThemePreference();
  }

  static const String _themeKey = 'swa_theme_mode';

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_themeKey);
    
    if (savedMode != null) {
      final mode = SwaThemeMode.values.firstWhere(
        (e) => e.name == savedMode,
        orElse: () => SwaThemeMode.system,
      );
      _updateTheme(mode);
    } else {
      // Détection automatique du thème système
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      _updateTheme(brightness == Brightness.dark ? SwaThemeMode.dark : SwaThemeMode.light);
    }
  }

  Future<void> _saveThemePreference(SwaThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  void _updateTheme(SwaThemeMode mode) {
    bool isDark = false;
    switch (mode) {
      case SwaThemeMode.light:
        isDark = false;
        break;
      case SwaThemeMode.dark:
        isDark = true;
        break;
      case SwaThemeMode.system:
        isDark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
        break;
    }
    state = ThemeState(mode: mode, isDark: isDark);
  }

  Future<void> setThemeMode(SwaThemeMode mode) async {
    _updateTheme(mode);
    await _saveThemePreference(mode);
  }

  Future<void> toggleTheme() async {
    final newMode = state.isDark ? SwaThemeMode.light : SwaThemeMode.dark;
    await setThemeMode(newMode);
  }

  ThemeData getTheme(BuildContext context) {
    return state.isDark ? SwaTheme.darkTheme : SwaTheme.lightTheme;
  }
}

// Provider pour le thème
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});

// Provider pour le ThemeData actuel
final themeDataProvider = Provider<ThemeData>((ref) {
  final themeState = ref.watch(themeProvider);
  return themeState.isDark ? SwaTheme.darkTheme : SwaTheme.lightTheme;
});

// Provider pour le mode de thème
final themeModeProvider = Provider<ThemeMode>((ref) {
  final swaMode = ref.watch(themeProvider).mode;
  switch (swaMode) {
    case SwaThemeMode.light:
      return ThemeMode.light;
    case SwaThemeMode.dark:
      return ThemeMode.dark;
    case SwaThemeMode.system:
      return ThemeMode.system;
  }
});

// Provider pour savoir si c'est le dark mode
final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider).isDark;
});
