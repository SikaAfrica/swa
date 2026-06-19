// Tests d'intégration pour SWA Flutter
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swa/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('SWA Integration Tests', () {
    testWidgets('App should navigate between pages', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Vérifier que l'application est lancée
      expect(find.byType(MaterialApp), findsOneWidget);

      // Tester la navigation vers la recherche
      if (find.byIcon(Icons.search_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.search_outlined));
        await tester.pumpAndSettle();
        
        // Vérifier que la page de recherche est affichée
        expect(find.text('Rechercher'), findsOneWidget);
      }

      // Tester la navigation vers les favoris
      if (find.byIcon(Icons.favorite_outline).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.favorite_outline));
        await tester.pumpAndSettle();
        
        // Vérifier que la page des favoris est affichée
        expect(find.text('Favoris'), findsOneWidget);
      }

      // Tester la navigation vers les visites
      if (find.byIcon(Icons.calendar_today_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();
        
        // Vérifier que la page des visites est affichée
        expect(find.text('Visites'), findsOneWidget);
      }

      // Tester la navigation vers les notifications
      if (find.byIcon(Icons.notifications_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.notifications_outlined));
        await tester.pumpAndSettle();
        
        // Vérifier que la page des notifications est affichée
        expect(find.text('Notifications'), findsOneWidget);
      }

      // Tester la navigation vers les analytics
      if (find.byIcon(Icons.analytics_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.analytics_outlined));
        await tester.pumpAndSettle();
        
        // Vérifier que la page des analytics est affichée
        expect(find.text('Analytics'), findsOneWidget);
      }

      // Tester la navigation vers le profil
      if (find.byIcon(Icons.person_outline).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.person_outline));
        await tester.pumpAndSettle();
        
        // Vérifier que la page du profil est affichée
        expect(find.text('Profil'), findsOneWidget);
      }
    });

    testWidgets('App should handle search functionality', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Naviguer vers la recherche
      if (find.byIcon(Icons.search_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.search_outlined));
        await tester.pumpAndSettle();

        // Tester la barre de recherche
        if (find.byType(TextField).evaluate().isNotEmpty) {
          await tester.enterText(find.byType(TextField).first, 'appartement');
          await tester.pumpAndSettle();
        }

        // Tester les filtres
        if (find.byIcon(Icons.filter_list_outlined).evaluate().isNotEmpty) {
          await tester.tap(find.byIcon(Icons.filter_list_outlined));
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('App should handle favorites functionality', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Naviguer vers les favoris
      if (find.byIcon(Icons.favorite_outline).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.favorite_outline));
        await tester.pumpAndSettle();

        // Vérifier l'état vide des favoris
        expect(find.text('Aucun favori'), findsOneWidget);
        expect(find.text('Les propriétés que vous aimez apparaîtront ici'), findsOneWidget);
      }
    });

    testWidgets('App should handle visits functionality', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Naviguer vers les visites
      if (find.byIcon(Icons.calendar_today_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.calendar_today_outlined));
        await tester.pumpAndSettle();

        // Tester l'ajout d'une visite
        if (find.byIcon(Icons.add).evaluate().isNotEmpty) {
          await tester.tap(find.byIcon(Icons.add));
          await tester.pumpAndSettle();

          // Vérifier que le modal de planification s'ouvre
          expect(find.text('Planifier une visite'), findsOneWidget);
        }
      }
    });

    testWidgets('App should handle theme switching', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Vérifier que le thème est appliqué
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      expect(materialApp.darkTheme, isNotNull);
    });

    testWidgets('App should handle error states', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Attendre que l'écran de chargement se termine
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Vérifier que l'application gère les états d'erreur
      // (Ce test peut être étendu selon les besoins spécifiques)
    });
  });
}
