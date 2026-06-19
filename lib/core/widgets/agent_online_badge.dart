import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/swa_theme.dart';
import '../providers/swa_providers.dart';

/// Badge indiquant si un agent est en ligne ou non.
/// S'utilise en overlay sur un avatar ou en ligne séparée.
class AgentOnlineBadge extends ConsumerWidget {
  final String agentId;
  final BadgeStyle style;

  const AgentOnlineBadge({
    super.key,
    required this.agentId,
    this.style = BadgeStyle.dot,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(agentOnlineStatusProvider(agentId));

    return statusAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (status) => switch (style) {
        BadgeStyle.dot => _Dot(isOnline: status.isOnline),
        BadgeStyle.pill => _Pill(isOnline: status.isOnline, lastSeen: status.lastSeen),
        BadgeStyle.text => _TextLabel(isOnline: status.isOnline, lastSeen: status.lastSeen),
      },
    );
  }
}

enum BadgeStyle { dot, pill, text }

// ── Point vert/gris (pour overlay sur avatar) ──────────────────────────────
class _Dot extends StatelessWidget {
  final bool isOnline;
  const _Dot({required this.isOnline});

  @override
  Widget build(BuildContext context) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: isOnline ? SwaTheme.success : SwaTheme.textTertiary,
          shape: BoxShape.circle,
          border: Border.all(color: SwaTheme.surface, width: 2),
        ),
      );
}

// ── Pill "En ligne" / "Hors ligne" ─────────────────────────────────────────
class _Pill extends StatelessWidget {
  final bool isOnline;
  final DateTime? lastSeen;
  const _Pill({required this.isOnline, this.lastSeen});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isOnline
              ? SwaTheme.success.withValues(alpha: 0.12)
              : SwaTheme.textTertiary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: isOnline ? SwaTheme.success : SwaTheme.textTertiary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              isOnline ? 'En ligne' : _lastSeenLabel(lastSeen),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isOnline ? SwaTheme.success : SwaTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
}

// ── Texte simple ────────────────────────────────────────────────────────────
class _TextLabel extends StatelessWidget {
  final bool isOnline;
  final DateTime? lastSeen;
  const _TextLabel({required this.isOnline, this.lastSeen});

  @override
  Widget build(BuildContext context) => Text(
        isOnline ? 'En ligne' : _lastSeenLabel(lastSeen),
        style: TextStyle(
          fontSize: 12,
          color: isOnline ? SwaTheme.success : SwaTheme.textSecondary,
        ),
      );
}

// ── Helper "Vu il y a X" ────────────────────────────────────────────────────
String _lastSeenLabel(DateTime? lastSeen) {
  if (lastSeen == null) return 'Hors ligne';
  final diff = DateTime.now().difference(lastSeen);
  if (diff.inMinutes < 1) return 'Vu à l\'instant';
  if (diff.inMinutes < 60) return 'Vu il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Vu il y a ${diff.inHours}h';
  if (diff.inDays == 1) return 'Vu hier';
  if (diff.inDays < 7) return 'Vu il y a ${diff.inDays}j';
  return 'Hors ligne';
}
