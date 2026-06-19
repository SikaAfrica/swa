import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app/app_providers.dart';
// SwaSpaceLayout supprimé pour éviter la duplication de navigation
import '../widgets/swa_header.dart';
import '../widgets/featured_properties.dart';
import '../widgets/quick_actions.dart';
import '../widgets/property_options.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appName = ref.watch(appNameProvider);
    final appColor = ref.watch(appColorProvider);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // Header SWA
            SwaHeader(
              appName: appName,
              appColor: appColor,
            ),
            
            // Contenu principal
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Actions rapides
                    const QuickActions(),
                    const SizedBox(height: 16),
                    
                    // Options de propriétés
                    const PropertyOptions(),
                    const SizedBox(height: 16),
                    
                    // Biens en vedette
                    const FeaturedProperties(),
                    const SizedBox(height: 20),
                    // Propriétés récentes (même logique : clic → espace, visite en ligne)
                    const RecentProperties(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
