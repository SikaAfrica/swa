// Panel alertes — utilisé dans le drawer gauche (onglet Alertes)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../pages/alerts_page.dart';

class AlertsPanel extends ConsumerWidget {
  const AlertsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsProvider);
    final hasSub = ref.watch(swaHasActiveSubscriptionProvider);

    if (!hasSub) {
      return _buildUpsell(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text('Alertes propriétés',
                    style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
              ),
              IconButton(
                icon: Icon(Icons.add_circle_outline, size: 20, color: SwaTheme.primary),
                tooltip: 'Nouvelle alerte',
                onPressed: () => _showCreate(context, ref),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
        Expanded(
          child: alertsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(
              child: TextButton.icon(
                onPressed: () => ref.invalidate(alertsProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ),
            data: (alerts) => alerts.isEmpty
                ? _buildEmpty(context, ref)
                : _buildList(context, ref, alerts),
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<PropertyAlert> alerts) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(alertsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        itemCount: alerts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _AlertMiniCard(
          alert: alerts[i],
          onToggle: (active) => _toggle(context, ref, alerts[i].alertId, active),
          onDelete: () => _delete(context, ref, alerts[i].alertId),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none_outlined, size: 40, color: SwaTheme.textTertiary),
          const SizedBox(height: 10),
          Text('Aucune alerte',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
          const SizedBox(height: 4),
          Text('Créez une alerte pour être notifié\ndès qu\'un bien correspond.',
              style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => _showCreate(context, ref),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Créer', style: TextStyle(fontSize: 13)),
            style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ],
      ),
    );
  }

  Widget _buildUpsell(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 36, color: SwaTheme.warning),
            const SizedBox(height: 10),
            Text('Fonctionnalité abonnés',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary),
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('Les alertes sont disponibles avec un abonnement Standard, Pro ou Infinite.',
                style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _showCreate(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateAlertSheet(onCreated: () => ref.invalidate(alertsProvider)),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, String alertId, bool active) async {
    try {
      final dio = ref.read(dioProvider);
      await dio.put('/swa/alerts/$alertId', data: {'active': active});
      ref.invalidate(alertsProvider);
    } catch (_) {}
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String alertId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer l\'alerte ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Supprimer', style: TextStyle(color: SwaTheme.error))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(dioProvider).delete('/swa/alerts/$alertId');
      ref.invalidate(alertsProvider);
    } catch (_) {}
  }
}

// ─── Mini card alerte (compacte pour le panel) ────────────────────────────────

class _AlertMiniCard extends StatelessWidget {
  final PropertyAlert alert;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _AlertMiniCard({required this.alert, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: SwaTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: alert.active ? SwaTheme.primary.withOpacity(0.25) : SwaTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_outlined,
                  size: 14, color: alert.active ? SwaTheme.primary : SwaTheme.textTertiary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(alert.name,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary),
                    overflow: TextOverflow.ellipsis),
              ),
              SizedBox(
                height: 20,
                child: Transform.scale(
                  scale: 0.7,
                  child: Switch(value: alert.active, onChanged: onToggle, activeColor: SwaTheme.primary),
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Icon(Icons.close, size: 14, color: SwaTheme.textTertiary),
              ),
            ],
          ),
          if (alert.city != null || alert.transaction != null || alert.maxPrice != null) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                if (alert.city != null) _tag(alert.city!),
                if (alert.transaction != null) _tag(alert.transaction == 'sale' ? 'Vente' : 'Location'),
                if (alert.maxPrice != null) _tag('≤${_fmt(alert.maxPrice!)}'),
              ],
            ),
          ],
          if (alert.lastTriggered != null) ...[
            const SizedBox(height: 4),
            Text('Dernier déclenchement : ${_fmtDate(alert.lastTriggered!)}',
                style: TextStyle(fontSize: 9, color: SwaTheme.textTertiary)),
          ],
        ],
      ),
    );
  }

  Widget _tag(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: SwaTheme.surface, borderRadius: BorderRadius.circular(6)),
        child: Text(label, style: TextStyle(fontSize: 10, color: SwaTheme.textSecondary)),
      );

  String _fmt(double v) =>
      v >= 1000000 ? '${(v / 1000000).toStringAsFixed(1)}M' : '${(v / 1000).toStringAsFixed(0)}k';
  String _fmtDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return iso;
    }
  }
}
