// Widget guard d'abonnement — affiche le contenu ou un écran d'upgrade
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/swa_theme.dart';
import '../providers/swa_providers.dart';
import '../models/sika_emoney_models.dart';

enum SubscriptionLevel { any, pro }

/// Entoure un widget avec un guard d'abonnement.
/// Si l'utilisateur n'a pas le niveau requis, affiche un écran d'upgrade.
class SubscriptionGate extends ConsumerWidget {
  final Widget child;
  final SubscriptionLevel required;
  final String? featureName;

  const SubscriptionGate({
    super.key,
    required this.child,
    this.required = SubscriptionLevel.any,
    this.featureName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subAsync = ref.watch(swaMySubscriptionProvider);

    return subAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => child, // En cas d'erreur, on laisse passer (le backend gérera)
      data: (sub) {
        final hasAccess = _hasAccess(sub);
        if (hasAccess) return child;
        return _UpgradeScreen(
          level: required,
          featureName: featureName,
          currentPlan: sub?.tier,
        );
      },
    );
  }

  bool _hasAccess(SikaEmoneySubscription? sub) {
    if (sub == null || sub.status != 'active') return false;
    if (required == SubscriptionLevel.any) return true;
    if (required == SubscriptionLevel.pro) {
      return sub.tier == 'pro' || sub.tier == 'infinite';
    }
    return false;
  }
}

class _UpgradeScreen extends StatelessWidget {
  final SubscriptionLevel level;
  final String? featureName;
  final String? currentPlan;

  const _UpgradeScreen({required this.level, this.featureName, this.currentPlan});

  @override
  Widget build(BuildContext context) {
    final isPro = level == SubscriptionLevel.pro;
    final planLabel = isPro ? 'Pro ou Infinite' : 'Standard, Pro ou Infinite';
    final planIcon = isPro ? Icons.workspace_premium : Icons.star_outline;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: SwaTheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(planIcon, size: 48, color: SwaTheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              featureName != null ? 'Accès à : $featureName' : 'Fonctionnalité premium',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Cette fonctionnalité est réservée aux abonnés $planLabel.',
              style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.5),
              textAlign: TextAlign.center,
            ),
            if (currentPlan != null && currentPlan != 'free') ...[
              const SizedBox(height: 8),
              Text(
                'Votre plan actuel : ${currentPlan!.toUpperCase()}',
                style: TextStyle(fontSize: 12, color: SwaTheme.textTertiary),
              ),
            ],
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/subscription'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SwaTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Passer au plan $planLabel',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text('Retour', style: TextStyle(color: SwaTheme.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
