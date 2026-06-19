// Tests unitaires pour SWA Flutter
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:swa/main.dart';
import 'package:swa/core/theme/swa_theme.dart';

void main() {
  group('SWA App Tests', () {
    testWidgets('App should start with loading screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: SwaApp(),
        ),
      );

      // Vérifier que l'écran de chargement est affiché
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Vérification de l\'authentification...'), findsOneWidget);
    });

    testWidgets('Theme should be applied correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SwaTheme.lightTheme,
          home: const Scaffold(
            body: Text('Test'),
          ),
        ),
      );

      // Vérifier que le thème est appliqué
      final textWidget = tester.widget<Text>(find.text('Test'));
      expect(textWidget.style?.color, SwaTheme.textPrimary);
    });
  });

  group('SwaTheme Tests', () {
    test('Theme colors should be defined', () {
      expect(SwaTheme.primary, const Color(0xFF6B7280));
      expect(SwaTheme.secondary, const Color(0xFF374151));
      expect(SwaTheme.accent, const Color(0xFF1F2937));
      expect(SwaTheme.surface, const Color(0xFFFFFFFF));
      expect(SwaTheme.background, const Color(0xFFF3F4F6));
      expect(SwaTheme.textPrimary, const Color(0xFF111827));
      expect(SwaTheme.textSecondary, const Color(0xFF6B7280));
      expect(SwaTheme.textTertiary, const Color(0xFF9CA3AF));
    });

    test('Theme should have light and dark variants', () {
      final lightTheme = SwaTheme.lightTheme;
      final darkTheme = SwaTheme.darkTheme;

      expect(lightTheme, isA<ThemeData>());
      expect(darkTheme, isA<ThemeData>());
      expect(lightTheme.brightness, Brightness.light);
      expect(darkTheme.brightness, Brightness.dark);
    });
  });
}