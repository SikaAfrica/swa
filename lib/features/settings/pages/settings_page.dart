import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/swa_app_bar.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _appVersion = '${info.version}+${info.buildNumber}');
    });
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color ?? SwaTheme.primary),
    );
  }

  Future<bool?> _confirm(String title, String body, String action) =>
      showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.error),
              child: Text(action, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final notifState = ref.watch(swaNotificationsProvider);
    final visitsState = ref.watch(swaVisitsNotifierProvider);

    final unreadCount = notifState.whenOrNull(
      data: (list) => list.where((n) => !n.isRead).length,
    ) ?? 0;

    final scheduledVisitsCount = visitsState.whenOrNull(
      data: (list) => list.where((v) => v.status == 'scheduled').length,
    ) ?? 0;

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(),
      body: ListView(
        padding: SwaTheme.paddingMedium,
        children: [

          // ── COMPTE ──────────────────────────────────────────────────────
          if (authState.isAuthenticated && user != null) ...[
            _section('Compte', first: true),
            _card([
              _infoRow(Icons.person_outline, 'Nom', user.name),
              _divider(),
              _infoRow(Icons.email_outlined, 'Email', user.email),
              _divider(),
              _actionRow(
                Icons.manage_accounts_outlined,
                'Modifier le profil',
                onTap: () => context.go('/profile'),
              ),
              _divider(),
              _actionRow(
                Icons.logout_rounded,
                'Se déconnecter',
                color: SwaTheme.error,
                onTap: () async {
                  final ok = await _confirm(
                    'Déconnexion',
                    'Voulez-vous vraiment vous déconnecter ?',
                    'Déconnecter',
                  );
                  if (ok == true) {
                    await ref.read(authStateProvider.notifier).logout();
                    if (mounted) context.go('/');
                  }
                },
              ),
            ]),
            const SizedBox(height: 24),
          ],

          // ── NOTIFICATIONS ────────────────────────────────────────────────
          if (authState.isAuthenticated) ...[
            _section('Notifications', first: false),
            _card([
              _statusRow(
                Icons.notifications_outlined,
                'Notifications non lues',
                unreadCount > 0 ? '$unreadCount non lue${unreadCount > 1 ? 's' : ''}' : 'Tout est lu',
                badge: unreadCount > 0,
              ),
              _divider(),
              _actionRow(
                Icons.done_all_rounded,
                'Tout marquer comme lu',
                onTap: unreadCount == 0 ? null : () async {
                  await ref.read(swaNotificationsProvider.notifier).markAllAsRead();
                  _snack('Toutes les notifications marquées comme lues', color: SwaTheme.success);
                },
                disabled: unreadCount == 0,
              ),
              _divider(),
              _actionRow(
                Icons.delete_sweep_outlined,
                'Supprimer toutes les notifications',
                color: SwaTheme.error,
                onTap: () async {
                  final ok = await _confirm(
                    'Supprimer les notifications',
                    'Toutes vos notifications seront supprimées définitivement.',
                    'Supprimer',
                  );
                  if (ok == true) {
                    final list = ref.read(swaNotificationsProvider).valueOrNull ?? [];
                    for (final n in list) {
                      await ref.read(swaNotificationsProvider.notifier).delete(n.id);
                    }
                    _snack('Notifications supprimées');
                  }
                },
              ),
            ]),
            const SizedBox(height: 24),

            // ── VISITES ────────────────────────────────────────────────────
            _section('Visites'),
            _card([
              _statusRow(
                Icons.calendar_today_outlined,
                'Visites planifiées',
                scheduledVisitsCount > 0
                    ? '$scheduledVisitsCount visite${scheduledVisitsCount > 1 ? 's' : ''} à venir'
                    : 'Aucune visite planifiée',
                badge: scheduledVisitsCount > 0,
              ),
              _divider(),
              _actionRow(
                Icons.calendar_month_outlined,
                'Voir mes visites',
                onTap: () => context.go('/visits'),
              ),
              _divider(),
              _actionRow(
                Icons.cancel_outlined,
                'Annuler toutes les visites planifiées',
                color: SwaTheme.error,
                onTap: scheduledVisitsCount == 0 ? null : () async {
                  final ok = await _confirm(
                    'Annuler toutes les visites',
                    '$scheduledVisitsCount visite${scheduledVisitsCount > 1 ? 's' : ''} planifiée${scheduledVisitsCount > 1 ? 's' : ''} seront annulées.',
                    'Annuler les visites',
                  );
                  if (ok == true) {
                    final list = ref.read(swaVisitsNotifierProvider).valueOrNull ?? [];
                    final scheduled = list.where((v) => v.status == 'scheduled').toList();
                    int cancelled = 0;
                    for (final v in scheduled) {
                      final ok = await ref.read(swaVisitsNotifierProvider.notifier).cancelVisit(v.id);
                      if (ok) cancelled++;
                    }
                    _snack('$cancelled visite${cancelled > 1 ? 's' : ''} annulée${cancelled > 1 ? 's' : ''}', color: SwaTheme.warning);
                  }
                },
                disabled: scheduledVisitsCount == 0,
              ),
            ]),
            const SizedBox(height: 24),
          ],

          // ── À PROPOS ────────────────────────────────────────────────────
          _section('À propos', first: !authState.isAuthenticated),
          _card([
            _infoRow(Icons.info_outline, 'Version', _appVersion.isNotEmpty ? _appVersion : '—'),
            _divider(),
            _infoRow(Icons.business_outlined, 'Application', 'SWA — Immobilier Intelligent'),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────────────────────

  Widget _section(String title, {bool first = false}) => Padding(
        padding: EdgeInsets.only(top: first ? 0 : 8, left: 4, bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: SwaTheme.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
      );

  Widget _card(List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(children: children),
      );

  Widget _divider() => const Divider(height: 1, indent: 56);

  Widget _infoRow(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon, color: SwaTheme.primary, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(
            value,
            style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
      );

  Widget _statusRow(IconData icon, String label, String status, {bool badge = false}) => ListTile(
        leading: Icon(icon, color: SwaTheme.primary, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badge ? SwaTheme.primary.withValues(alpha: 0.1) : SwaTheme.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: badge ? SwaTheme.primary : SwaTheme.textSecondary,
            ),
          ),
        ),
      );

  Widget _actionRow(
    IconData icon,
    String label, {
    required VoidCallback? onTap,
    Color? color,
    bool disabled = false,
  }) {
    final effectiveColor = disabled
        ? SwaTheme.textTertiary
        : (color ?? SwaTheme.primary);
    return ListTile(
      enabled: !disabled,
      leading: Icon(icon, color: effectiveColor, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: disabled ? SwaTheme.textTertiary : color,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: SwaTheme.textTertiary, size: 20),
      onTap: disabled ? null : onTap,
    );
  }
}
