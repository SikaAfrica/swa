// Page Abonnement SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';

class SubscriptionPage extends ConsumerStatefulWidget {
  const SubscriptionPage({super.key});

  @override
  ConsumerState<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends ConsumerState<SubscriptionPage>
    with SingleTickerProviderStateMixin {
  String _selectedMethod = 'wave';
  bool _loading = false;
  late TabController _tabController;

  static const _methods = [
    {'id': 'wave', 'label': 'Wave', 'icon': Icons.waves},
    {'id': 'orange', 'label': 'Orange Money', 'icon': Icons.phone_android},
    {'id': 'mtn', 'label': 'MTN Money', 'icon': Icons.phone_android},
    {'id': 'moov', 'label': 'Moov Money', 'icon': Icons.account_balance_wallet},
  ];

  static const _planColors = {
    'standard': Color(0xFF1A73E8),
    'pro': Color(0xFF6C5CE7),
    'infinite': Color(0xFFE17055),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _subscribe(String planId) async {
    setState(() => _loading = true);
    try {
      // Étape 1: Initier le paiement via le service sandbox
      final dio = ref.read(dioProvider);
      final response = await dio.post('/swa/payments/initiate', data: {
        'plan_id': planId,
        'method': _selectedMethod,
      });
      
      final payment = response.data as Map<String, dynamic>;
      final paymentId = payment['payment_id'] as String;
      
      if (!mounted) return;
      
      // Étape 2: Afficher bottom sheet sandbox pour confirmer/annuler
      final confirmed = await _showSandboxPaymentSheet(
        context,
        planId: planId,
        method: _selectedMethod,
        amount: payment['amount'] as int,
        paymentId: paymentId,
      );
      
      if (confirmed == true) {
        // Confirmer le paiement
        await dio.post('/swa/payments/$paymentId/confirm');
        ref.invalidate(swaMySubscriptionProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Paiement confirmé ! Abonnement activé.'),
              backgroundColor: SwaTheme.success,
            ),
          );
        }
      } else if (confirmed == false) {
        // Simuler échec
        await dio.post('/swa/payments/$paymentId/fail', queryParameters: {'reason': 'Annulé par utilisateur'});
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('❌ Paiement annulé (mode test).'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool?> _showSandboxPaymentSheet(
    BuildContext context, {
    required String planId,
    required String method,
    required int amount,
    required String paymentId,
  }) async {
    final color = _planColors[planId] ?? SwaTheme.primary;
    
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Badge TEST
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '🧪 MODE TEST (SANDBOX)',
                style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 20),
            Icon(
              _getPaymentIcon(method),
              size: 48,
              color: color,
            ),
            const SizedBox(height: 16),
            Text(
              'Paiement $_selectedMethod',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              '${amount ~/ 1000}k XOF',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              'ID: $paymentId',
              style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ceci est une simulation. Aucun vrai argent ne sera prélevé.',
              style: TextStyle(fontSize: 13, color: Colors.orange),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SwaTheme.error,
                      side: BorderSide(color: SwaTheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('❌ Échouer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SwaTheme.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('✅ Confirmer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    return switch (method) {
      'wave' => Icons.waves,
      'moov' => Icons.account_balance_wallet,
      _ => Icons.phone_android,
    };
  }

  Future<void> _cancel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler l\'abonnement'),
        content: const Text('Votre abonnement sera annulé immédiatement.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.error),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _loading = true);
    try {
      await swaCancelSubscription(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Abonnement annulé'), backgroundColor: Colors.orange),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(swaSubscriptionPlansProvider);
    final mySubAsync = ref.watch(swaMySubscriptionProvider);

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: Image.asset(
          'assets/images/logo.png',
          height: 48,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Text('Abonnement', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        centerTitle: true,
        backgroundColor: SwaTheme.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: TabBar(
            controller: _tabController,
            labelColor: SwaTheme.primary,
            unselectedLabelColor: SwaTheme.textSecondary,
            indicatorColor: SwaTheme.primary,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'Standard'),
              Tab(text: 'Pro'),
              Tab(text: 'Infini'),
            ],
          ),
        ),
      ),
      body: mySubAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erreur de chargement')),
        data: (activeSub) => plansAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('Impossible de charger les plans')),
          data: (plans) {
            // Sync tab to active plan on first build
            if (activeSub != null) {
              final idx = plans.indexWhere((p) => p.id == activeSub.planId);
              if (idx >= 0 && _tabController.index != idx) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _tabController.animateTo(idx);
                });
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (activeSub != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: _ActiveSubCard(sub: activeSub, onCancel: _cancel, loading: _loading),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _buildPaymentMethodSelector(),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: plans.map((plan) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        child: _PlanCard(
                          plan: plan,
                          isActive: activeSub?.planId == plan.id,
                          loading: _loading,
                          onSubscribe: () => _subscribe(plan.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _buildLiveInfo(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mode de paiement', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        Row(
          children: _methods.map((m) {
            final selected = _selectedMethod == m['id'];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMethod = m['id'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? SwaTheme.primary.withOpacity(0.08) : SwaTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? SwaTheme.primary : Colors.grey.shade200,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(m['icon'] as IconData, color: selected ? SwaTheme.primary : SwaTheme.textSecondary, size: 18),
                        const SizedBox(height: 3),
                        Text(m['label'] as String, style: TextStyle(fontSize: 9, color: selected ? SwaTheme.primary : SwaTheme.textSecondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLiveInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SwaTheme.info.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwaTheme.info.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: SwaTheme.info, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Standard : 90 min/mois · Pro : 200 min/mois · Infini : illimité\nAu-delà : 1 000 XOF / 20 min supplémentaires.',
              style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Carte Abonnement Actif ───────────────────────────────────────────────────

class _ActiveSubCard extends StatelessWidget {
  final SwaActiveSubscription sub;
  final VoidCallback onCancel;
  final bool loading;

  const _ActiveSubCard({required this.sub, required this.onCancel, required this.loading});

  @override
  Widget build(BuildContext context) {
    final daysLeft = sub.expiresAt.difference(DateTime.now()).inDays;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [SwaTheme.success, SwaTheme.success.withOpacity(0.75)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text('Plan ${sub.planName} actif', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 10),
          Text('Expire dans $daysLeft jours', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            sub.liveUnlimited
                ? '🎤 Communication live illimitée'
                : '🎤 ${sub.liveMinutesRemaining ?? 60} min live restantes ce mois',
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: loading ? null : onCancel,
              style: TextButton.styleFrom(foregroundColor: Colors.white.withOpacity(0.85)),
              child: const Text('Annuler l\'abonnement', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Carte Plan ───────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  final SwaSubscriptionPlan plan;
  final bool isActive;
  final bool loading;
  final VoidCallback onSubscribe;

  const _PlanCard({required this.plan, required this.isActive, required this.loading, required this.onSubscribe});

  Color get _color {
    switch (plan.id) {
      case 'pro': return const Color(0xFF6C5CE7);
      case 'infinite': return const Color(0xFFE17055);
      default: return SwaTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isActive ? _color : Colors.grey.shade200, width: isActive ? 2 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.07),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Icon(plan.id == 'infinite' ? Icons.all_inclusive : plan.id == 'pro' ? Icons.star : Icons.home, color: _color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(plan.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: _color)),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Actif', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                if (plan.id == 'pro' && !isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _color.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                    child: Text('Populaire', style: TextStyle(color: _color, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_formatPrice(plan.price)}', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: SwaTheme.textPrimary)),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('${plan.currency}/mois', style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...plan.features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, color: _color, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(f, style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.4))),
                    ],
                  ),
                )),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isActive || loading ? null : onSubscribe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(isActive ? 'Plan actuel' : 'Choisir ce plan', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(int price) {
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)}k';
    return '$price';
  }
}
