// Page Alertes SWA — Gestion des alertes propriétés (abonnés uniquement)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/ui/subscription_gate.dart';
import '../../../core/widgets/swa_app_bar.dart';

// ─── Modèle ───────────────────────────────────────────────────────────────────

class PropertyAlert {
  final String alertId;
  final String name;
  final bool active;
  final String? city;
  final String? transaction;
  final String? propertyType;
  final double? minPrice;
  final double? maxPrice;
  final int? minBedrooms;
  final String? lastTriggered;

  const PropertyAlert({
    required this.alertId,
    required this.name,
    required this.active,
    this.city,
    this.transaction,
    this.propertyType,
    this.minPrice,
    this.maxPrice,
    this.minBedrooms,
    this.lastTriggered,
  });

  factory PropertyAlert.fromJson(Map<String, dynamic> j) => PropertyAlert(
        alertId: j['alert_id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        active: j['active'] as bool? ?? true,
        city: j['city'] as String?,
        transaction: j['transaction'] as String?,
        propertyType: j['property_type'] as String?,
        minPrice: (j['min_price'] as num?)?.toDouble(),
        maxPrice: (j['max_price'] as num?)?.toDouble(),
        minBedrooms: (j['min_bedrooms'] as num?)?.toInt(),
        lastTriggered: j['last_triggered'] as String?,
      );
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final alertsProvider = FutureProvider<List<PropertyAlert>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get('/swa/alerts');
    final data = response.data as Map<String, dynamic>;
    final items = data['alerts'] as List? ?? [];
    return items.map((e) => PropertyAlert.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  } catch (_) {
    return [];
  }
});

// ─── Page ─────────────────────────────────────────────────────────────────────

class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsProvider);

    return SubscriptionGate(
      required: SubscriptionLevel.any,
      featureName: 'Alertes propriétés',
      child: Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: SwaTheme.primary),
            onPressed: () => _showCreateAlert(context, ref),
            tooltip: 'Créer une alerte',
          ),
        ],
      ),
      body: alertsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildError(context, ref, e),
        data: (alerts) => alerts.isEmpty ? _buildEmpty(context, ref) : _buildList(context, ref, alerts),
      ),
    ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<PropertyAlert> alerts) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(alertsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: alerts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _AlertCard(
          alert: alerts[i],
          onToggle: (active) => _toggleAlert(context, ref, alerts[i].alertId, active),
          onDelete: () => _deleteAlert(context, ref, alerts[i].alertId),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none_outlined, size: 60, color: SwaTheme.textTertiary),
          const SizedBox(height: 14),
          Text('Aucune alerte configurée',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary)),
          const SizedBox(height: 6),
          Text('Créez une alerte pour être notifié\nquand une propriété correspond à vos critères.',
              style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showCreateAlert(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Créer une alerte'),
            style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object e) {
    final is403 = e.toString().contains('403') || e.toString().contains('abonnés');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(is403 ? Icons.lock_outline : Icons.error_outline,
                size: 52, color: is403 ? SwaTheme.warning : SwaTheme.error),
            const SizedBox(height: 14),
            Text(
              is403 ? 'Fonctionnalité réservée aux abonnés' : 'Erreur de chargement',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: SwaTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              is403
                  ? 'Les alertes sont disponibles avec les plans Standard, Pro et Infinite.'
                  : 'Impossible de charger vos alertes.',
              style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (!is403)
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(alertsProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary, foregroundColor: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleAlert(BuildContext context, WidgetRef ref, String alertId, bool active) async {
    try {
      final dio = ref.read(dioProvider);
      await dio.put('/swa/alerts/$alertId', data: {'active': active});
      ref.invalidate(alertsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  Future<void> _deleteAlert(BuildContext context, WidgetRef ref, String alertId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer l\'alerte ?'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Supprimer', style: TextStyle(color: SwaTheme.error))),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final dio = ref.read(dioProvider);
      await dio.delete('/swa/alerts/$alertId');
      ref.invalidate(alertsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Alerte supprimée'), backgroundColor: SwaTheme.success),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  void _showCreateAlert(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateAlertSheet(onCreated: () => ref.invalidate(alertsProvider)),
    );
  }
}

// ─── Carte alerte ─────────────────────────────────────────────────────────────

class _AlertCard extends StatelessWidget {
  final PropertyAlert alert;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _AlertCard({required this.alert, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: alert.active ? SwaTheme.primary.withOpacity(0.3) : SwaTheme.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_outlined,
                  size: 18, color: alert.active ? SwaTheme.primary : SwaTheme.textTertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(alert.name,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: SwaTheme.textPrimary)),
              ),
              Switch(
                value: alert.active,
                onChanged: onToggle,
                activeColor: SwaTheme.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, size: 18, color: SwaTheme.error),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (alert.city != null) _chip(Icons.location_on_outlined, alert.city!),
              if (alert.transaction != null)
                _chip(Icons.swap_horiz_outlined, alert.transaction == 'sale' ? 'Vente' : 'Location'),
              if (alert.propertyType != null) _chip(Icons.home_outlined, alert.propertyType!),
              if (alert.maxPrice != null) _chip(Icons.price_check_outlined, '≤ ${_fmt(alert.maxPrice!)} XOF'),
              if (alert.minBedrooms != null) _chip(Icons.bed_outlined, '${alert.minBedrooms}+ ch.'),
            ],
          ),
          if (alert.lastTriggered != null) ...[
            const SizedBox(height: 8),
            Text('Dernière notification : ${_fmtDate(alert.lastTriggered!)}',
                style: TextStyle(fontSize: 10, color: SwaTheme.textTertiary)),
          ],
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SwaTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SwaTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: SwaTheme.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: SwaTheme.textSecondary)),
        ],
      ),
    );
  }

  String _fmt(double v) => v >= 1000000 ? '${(v / 1000000).toStringAsFixed(1)}M' : '${(v / 1000).toStringAsFixed(0)}k';
  String _fmtDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return iso;
    }
  }
}

// ─── Formulaire création alerte ───────────────────────────────────────────────

class CreateAlertSheet extends ConsumerStatefulWidget {
  final VoidCallback onCreated;
  const CreateAlertSheet({required this.onCreated});

  @override
  ConsumerState<CreateAlertSheet> createState() => _CreateAlertSheetState();
}

class _CreateAlertSheetState extends ConsumerState<CreateAlertSheet> {
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  String? _transaction;
  String? _propertyType;
  int? _minBedrooms;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _maxPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/swa/alerts', data: {
        'name': _nameCtrl.text.trim(),
        if (_cityCtrl.text.trim().isNotEmpty) 'city': _cityCtrl.text.trim(),
        if (_transaction != null) 'transaction': _transaction,
        if (_propertyType != null) 'property_type': _propertyType,
        if (_maxPriceCtrl.text.trim().isNotEmpty)
          'max_price': double.tryParse(_maxPriceCtrl.text.trim()),
        if (_minBedrooms != null) 'min_bedrooms': _minBedrooms,
      });
      widget.onCreated();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 14),
              Text('Nouvelle alerte', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
              const SizedBox(height: 4),
              Text('Soyez notifié dès qu\'une propriété correspond à vos critères.',
                  style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nom de l\'alerte *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cityCtrl,
                decoration: const InputDecoration(labelText: 'Ville', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _transaction,
                decoration: const InputDecoration(labelText: 'Type transaction', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Toutes')),
                  DropdownMenuItem(value: 'sale', child: Text('Vente')),
                  DropdownMenuItem(value: 'rent', child: Text('Location')),
                ],
                onChanged: (v) => setState(() => _transaction = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _propertyType,
                decoration: const InputDecoration(labelText: 'Type de bien', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Tous')),
                  DropdownMenuItem(value: 'apartment', child: Text('Appartement')),
                  DropdownMenuItem(value: 'villa', child: Text('Villa')),
                  DropdownMenuItem(value: 'land', child: Text('Terrain')),
                  DropdownMenuItem(value: 'commercial', child: Text('Commercial')),
                ],
                onChanged: (v) => setState(() => _propertyType = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _maxPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Prix max (XOF)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _minBedrooms,
                decoration: const InputDecoration(labelText: 'Chambres min', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Peu importe')),
                  DropdownMenuItem(value: 1, child: Text('1+')),
                  DropdownMenuItem(value: 2, child: Text('2+')),
                  DropdownMenuItem(value: 3, child: Text('3+')),
                  DropdownMenuItem(value: 4, child: Text('4+')),
                ],
                onChanged: (v) => setState(() => _minBedrooms = v),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: SwaTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Créer l\'alerte', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
