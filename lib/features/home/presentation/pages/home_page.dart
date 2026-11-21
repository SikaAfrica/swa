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

  Widget _buildSikaPrimeSection(BuildContext context, Color appColor) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            appColor.withValues(alpha: 0.1),
            appColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium, color: appColor, size: 24),
              const SizedBox(width: 8),
              Text(
                'SIKA PRIME',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: appColor,
                ) ?? TextStyle(fontWeight: FontWeight.w800, color: appColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Un abonnement premium pour tout l\'écosystème SIKA AFRICA: SWA, LOTO, ATTA, et plus encore.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ) ?? TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              // TODO: Naviguer vers la page SIKA PRIME
            },
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Découvrir SIKA PRIME'),
            style: FilledButton.styleFrom(
              backgroundColor: appColor,
              minimumSize: const Size(double.infinity, 44),
            ),
          ),
        ],
      ),
    );
  }

}
