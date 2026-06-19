// Page Rapports de marché SWA — réservée aux abonnés Pro et Infinite
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/ui/subscription_gate.dart';
import '../../../core/widgets/swa_app_bar.dart';

// ─── Providers ────────────────────────────────────────────────────────────────

final _marketSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/swa/reports/market-summary');
  return Map<String, dynamic>.from(response.data as Map);
});

final _byCityProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/swa/reports/by-city');
  final data = response.data as Map<String, dynamic>;
  return List<Map<String, dynamic>>.from(
      (data['cities'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
});

final _byTypeProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/swa/reports/by-type');
  final data = response.data as Map<String, dynamic>;
  return List<Map<String, dynamic>>.from(
      (data['by_type'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
});

final _priceTrendProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/swa/reports/price-trend', queryParameters: {'months': 6});
  final data = response.data as Map<String, dynamic>;
  return List<Map<String, dynamic>>.from(
      (data['trend'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
});

// ─── Page ─────────────────────────────────────────────────────────────────────

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(_marketSummaryProvider);

    return SubscriptionGate(
      required: SubscriptionLevel.pro,
      featureName: 'Rapports de marché',
      child: Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildAccessError(context, e),
        data: (_) => _buildContent(context, ref),
      ),
    ),
    );
  }

  Widget _buildAccessError(BuildContext context, Object e) {
    final is403 = e.toString().contains('403') || e.toString().contains('Pro');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(is403 ? Icons.lock_outline : Icons.error_outline,
                size: 56, color: is403 ? SwaTheme.warning : SwaTheme.error),
            const SizedBox(height: 16),
            Text(
              is403 ? 'Fonctionnalité Pro' : 'Erreur de chargement',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              is403
                  ? 'Les rapports de marché sont disponibles avec les plans Pro et Infinite.'
                  : 'Impossible de charger les rapports.',
              style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (is403) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.push('/subscription'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Voir les abonnements', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(_marketSummaryProvider);
        ref.invalidate(_byCityProvider);
        ref.invalidate(_byTypeProvider);
        ref.invalidate(_priceTrendProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle(title: 'Vue d\'ensemble', icon: Icons.bar_chart_outlined),
          const SizedBox(height: 10),
          _SummarySection(summaryAsync: ref.watch(_marketSummaryProvider)),
          const SizedBox(height: 20),
          _SectionTitle(title: 'Répartition par type', icon: Icons.home_outlined),
          const SizedBox(height: 10),
          _ByTypeSection(byTypeAsync: ref.watch(_byTypeProvider)),
          const SizedBox(height: 20),
          _SectionTitle(title: 'Top villes', icon: Icons.location_city_outlined),
          const SizedBox(height: 10),
          _ByCitySection(byCityAsync: ref.watch(_byCityProvider)),
          const SizedBox(height: 20),
          _SectionTitle(title: 'Tendance des prix (6 mois)', icon: Icons.trending_up_outlined),
          const SizedBox(height: 10),
          _PriceTrendSection(trendAsync: ref.watch(_priceTrendProvider)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─── Section Titre ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: SwaTheme.primary),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary)),
      ],
    );
  }
}

// ─── Résumé ───────────────────────────────────────────────────────────────────

class _SummarySection extends StatelessWidget {
  final AsyncValue<Map<String, dynamic>> summaryAsync;
  const _SummarySection({required this.summaryAsync});

  @override
  Widget build(BuildContext context) {
    return summaryAsync.when(
      loading: () => const _LoadingCard(),
      error: (_, __) => const SizedBox.shrink(),
      data: (data) {
        final total = data['total_properties'] as int? ?? 0;
        final byTx = List<Map<String, dynamic>>.from(
            (data['by_transaction'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
        return Column(
          children: [
            _StatCard(label: 'Total propriétés', value: '$total', icon: Icons.home_work_outlined, color: SwaTheme.primary),
            const SizedBox(height: 8),
            Row(
              children: byTx.map((tx) {
                final name = tx['transaction'] == 'sale' ? 'Vente' : tx['transaction'] == 'rent' ? 'Location' : (tx['transaction'] ?? 'Autre').toString();
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _StatCard(
                      label: name,
                      value: '${tx['count']}',
                      sub: '~${_fmt(tx['avg_price'] as num? ?? 0)} XOF',
                      icon: tx['transaction'] == 'sale' ? Icons.sell_outlined : Icons.key_outlined,
                      color: tx['transaction'] == 'sale' ? SwaTheme.success : SwaTheme.info,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  String _fmt(num v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }
}

// ─── Par type ─────────────────────────────────────────────────────────────────

class _ByTypeSection extends StatelessWidget {
  final AsyncValue<List<Map<String, dynamic>>> byTypeAsync;
  const _ByTypeSection({required this.byTypeAsync});

  @override
  Widget build(BuildContext context) {
    return byTypeAsync.when(
      loading: () => const _LoadingCard(),
      error: (_, __) => const SizedBox.shrink(),
      data: (types) {
        if (types.isEmpty) return _emptyCard('Aucune donnée disponible');
        final total = types.fold<int>(0, (sum, t) => sum + (t['count'] as int? ?? 0));
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDeco(),
          child: Column(
            children: types.map((t) {
              final count = t['count'] as int? ?? 0;
              final pct = total > 0 ? count / total : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(t['type'] as String? ?? '-',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary))),
                      Text('$count bien${count > 1 ? 's' : ''}',
                          style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
                    ]),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: pct,
                      backgroundColor: SwaTheme.background,
                      color: SwaTheme.primary,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 2),
                    Text('Prix moy. : ${_fmt(t['avg_price'] as num? ?? 0)} XOF',
                        style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary)),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _fmt(num v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }
}

// ─── Par ville ────────────────────────────────────────────────────────────────

class _ByCitySection extends StatelessWidget {
  final AsyncValue<List<Map<String, dynamic>>> byCityAsync;
  const _ByCitySection({required this.byCityAsync});

  @override
  Widget build(BuildContext context) {
    return byCityAsync.when(
      loading: () => const _LoadingCard(),
      error: (_, __) => const SizedBox.shrink(),
      data: (cities) {
        if (cities.isEmpty) return _emptyCard('Aucune donnée disponible');
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDeco(),
          child: Column(
            children: cities.asMap().entries.map((entry) {
              final i = entry.key;
              final c = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(color: SwaTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                      child: Center(child: Text('${i + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: SwaTheme.primary))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['city'] as String? ?? '-', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
                        Text('Prix moy. : ${_fmt(c['avg_price'] as num? ?? 0)} XOF',
                            style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary)),
                      ],
                    )),
                    Text('${c['count']} biens', style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _fmt(num v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }
}

// ─── Tendance prix ────────────────────────────────────────────────────────────

class _PriceTrendSection extends StatelessWidget {
  final AsyncValue<List<Map<String, dynamic>>> trendAsync;
  const _PriceTrendSection({required this.trendAsync});

  @override
  Widget build(BuildContext context) {
    return trendAsync.when(
      loading: () => const _LoadingCard(),
      error: (_, __) => const SizedBox.shrink(),
      data: (trend) {
        if (trend.isEmpty) return _emptyCard('Pas assez de données pour afficher la tendance');
        final maxPrice = trend.fold<double>(
            0, (m, t) => (t['avg_price'] as num? ?? 0).toDouble() > m ? (t['avg_price'] as num).toDouble() : m);

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDeco(),
          child: Column(
            children: trend.map((t) {
              final price = (t['avg_price'] as num? ?? 0).toDouble();
              final pct = maxPrice > 0 ? price / maxPrice : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(width: 60, child: Text(t['period'] as String? ?? '-',
                        style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary))),
                    const SizedBox(width: 8),
                    Expanded(child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: SwaTheme.background,
                      color: SwaTheme.primary,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    )),
                    const SizedBox(width: 8),
                    Text(_fmt(price), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }
}

// ─── Helpers UI ───────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, this.sub, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary)),
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: SwaTheme.textPrimary)),
              if (sub != null) Text(sub!, style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: _cardDeco(),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

Widget _emptyCard(String msg) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: _cardDeco(),
    child: Center(child: Text(msg, style: TextStyle(color: SwaTheme.textTertiary, fontSize: 13))),
  );
}

BoxDecoration _cardDeco() => BoxDecoration(
      color: SwaTheme.surface,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
    );
