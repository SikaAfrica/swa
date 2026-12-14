// Page Abonnement SWA - Version Sika Emoney
// Design amélioré avec graphiques et statistiques
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/swa_refresh_indicator.dart';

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
    'swa_standard': Color(0xFF1A73E8),
    'swa_pro': Color(0xFF6C5CE7),
    'swa_infinite': Color(0xFFE17055),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _subscribe(String planId) async {
    setState(() => _loading = true);
    try {
      // Utiliser Sika Emoney pour créer l'abonnement
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/swa/subscriptions/subscribe',
        data: {'plan_id': planId, 'payment_method': _selectedMethod},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Abonnement créé avec succès!'),
          backgroundColor: SwaTheme.success,
        ),
      );

      // Rafraîchir les données
      ref.invalidate(swaMySubscriptionProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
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
        title: const Text(
          'Abonnement Sika Emoney',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: SwaTheme.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: SwaTheme.primary,
          unselectedLabelColor: SwaTheme.textSecondary,
          indicatorColor: SwaTheme.primary,
          tabs: const [
            Tab(text: 'Plans'),
            Tab(text: 'Statistiques'),
          ],
        ),
      ),
      body: SwaRefreshIndicator(
        onRefresh: () async {
          ref.invalidate(swaMySubscriptionProvider);
          ref.invalidate(swaSubscriptionPlansProvider);
        },
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPlansTab(plansAsync, mySubAsync),
            _buildStatisticsTab(mySubAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildPlansTab(AsyncValue plansAsync, AsyncValue mySubAsync) {
    return mySubAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Erreur de chargement')),
      data: (activeSub) => plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Impossible de charger les plans')),
        data: (plans) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (activeSub != null)
                  _ActiveSubCard(
                    sub: activeSub,
                    onCancel: () => _cancelSubscription(),
                  ),
                const SizedBox(height: 16),
                _buildPaymentMethodSelector(),
                const SizedBox(height: 16),
                ...plans.map(
                  (plan) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _PlanCard(
                      plan: plan,
                      isActive: activeSub?.planId == plan.planId,
                      loading: _loading,
                      onSubscribe: () => _subscribe(plan.planId),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatisticsTab(AsyncValue mySubAsync) {
    return mySubAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Erreur de chargement')),
      data: (activeSub) {
        if (activeSub == null) {
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.subscriptions, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucun abonnement actif',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildRevenueCard(),
              const SizedBox(height: 16),
              _buildLiveUsageChart(),
              const SizedBox(height: 16),
              _buildSubscriptionDetails(activeSub),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [SwaTheme.primary, SwaTheme.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenus ce mois',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            '125,000 XOF',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.trending_up, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              const Text(
                '+15%',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Text(
                'vs mois dernier',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveUsageChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Utilisation Live',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 30),
                      FlSpot(1, 45),
                      FlSpot(2, 60),
                      FlSpot(3, 75),
                      FlSpot(4, 90),
                      FlSpot(5, 60),
                      FlSpot(6, 85),
                    ],
                    isCurved: true,
                    color: SwaTheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Minutes live par jour',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionDetails(dynamic activeSub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails de l\'abonnement',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Plan', activeSub.planName ?? 'Standard'),
          _buildDetailRow('Statut', activeSub.status ?? 'Actif'),
          _buildDetailRow('Date de début', _formatDate(activeSub.startDate)),
          _buildDetailRow('Date de fin', _formatDate(activeSub.endDate)),
          _buildDetailRow('Prix', '${activeSub.priceMonthly ?? 0} XOF/mois'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final d = date is DateTime ? date : DateTime.parse(date.toString());
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return 'N/A';
    }
  }

  Future<void> _cancelSubscription() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler l\'abonnement'),
        content: const Text('Votre abonnement sera annulé immédiatement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Non'),
          ),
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
        const SnackBar(
          content: Text('Abonnement annulé'),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mode de paiement',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: _methods.map((m) {
            final selected = _selectedMethod == m['id'];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _selectedMethod = m['id'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? SwaTheme.primary.withOpacity(0.08)
                          : SwaTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? SwaTheme.primary
                            : Colors.grey.shade200,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          m['icon'] as IconData,
                          color: selected
                              ? SwaTheme.primary
                              : SwaTheme.textSecondary,
                          size: 18,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          m['label'] as String,
                          style: TextStyle(
                            fontSize: 9,
                            color: selected
                                ? SwaTheme.primary
                                : SwaTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
}

// ─── Carte Abonnement Actif ───────────────────────────────────────────────────

class _ActiveSubCard extends StatelessWidget {
  final dynamic sub;
  final VoidCallback onCancel;

  const _ActiveSubCard({required this.sub, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [SwaTheme.success, SwaTheme.success.withOpacity(0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Text(
                'Plan actif',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            sub.planName ?? 'Standard',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withOpacity(0.85),
              ),
              child: const Text(
                'Annuler l\'abonnement',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Carte Plan ───────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  final dynamic plan;
  final bool isActive;
  final bool loading;
  final VoidCallback onSubscribe;

  const _PlanCard({
    required this.plan,
    required this.isActive,
    required this.loading,
    required this.onSubscribe,
  });

  Color get _color {
    final planId = plan.planId ?? '';
    if (planId.contains('pro')) return const Color(0xFF6C5CE7);
    if (planId.contains('infinite')) return const Color(0xFFE17055);
    return SwaTheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? _color : Colors.grey.shade200,
          width: isActive ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.07),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  plan.planId?.contains('infinite') == true
                      ? Icons.all_inclusive
                      : plan.planId?.contains('pro') == true
                      ? Icons.star
                      : Icons.home,
                  color: _color,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    plan.name ?? 'Standard',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: _color,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Actif',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
                    Text(
                      '${plan.priceMonthly ?? 0}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'XOF/mois',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...(plan.features as List<dynamic> ?? []).map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: _color,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            f.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!isActive)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : onSubscribe,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'S\'abonner',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
