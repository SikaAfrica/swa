// Empty States SWA Premium - États vides élégants et illustrés
import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';
import '../animations/swa_animations.dart';

/// Type d'empty state
enum SwaEmptyStateType {
  noProperties,
  noFavorites,
  noVisits,
  noSearchResults,
  noNotifications,
  noContracts,
  noAgents,
  noMessages,
  noConnection,
  generic,
}

/// Empty State générique avec illustration
class SwaEmptyState extends StatelessWidget {
  final SwaEmptyStateType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? customIcon;

  const SwaEmptyState({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (icon, defaultTitle, defaultMessage) = _getContent(type);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SwaTheme.spacingXl),
        child: SwaAnimations.fadeIn(
          duration: SwaTheme.durationSlow,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Illustration/Icon
              _buildIllustration(type, isDark),
              const SizedBox(height: SwaTheme.spacingLg),
              // Icon principal
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isDark 
                      ? SwaTheme.primary.withOpacity(0.1)
                      : SwaTheme.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  customIcon ?? icon,
                  size: 40,
                  color: SwaTheme.primary,
                ),
              ),
              const SizedBox(height: SwaTheme.spacingLg),
              // Titre
              Text(
                title ?? defaultTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: SwaTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: SwaTheme.spacingSm),
              // Message
              Text(
                message ?? defaultMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: SwaTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: SwaTheme.spacingLg),
              // Bouton d'action
              if (onAction != null && actionLabel != null)
                ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(actionLabel!),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: SwaTheme.spacingLg,
                      vertical: SwaTheme.spacingMd,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(SwaEmptyStateType type, bool isDark) {
    switch (type) {
      case SwaEmptyStateType.noProperties:
        return _PropertyIllustration(isDark: isDark);
      case SwaEmptyStateType.noFavorites:
        return _FavoriteIllustration(isDark: isDark);
      case SwaEmptyStateType.noVisits:
        return _VisitIllustration(isDark: isDark);
      case SwaEmptyStateType.noSearchResults:
        return _SearchIllustration(isDark: isDark);
      case SwaEmptyStateType.noNotifications:
        return _NotificationIllustration(isDark: isDark);
      case SwaEmptyStateType.noContracts:
        return _ContractIllustration(isDark: isDark);
      case SwaEmptyStateType.noAgents:
        return _AgentIllustration(isDark: isDark);
      case SwaEmptyStateType.noMessages:
        return _MessageIllustration(isDark: isDark);
      case SwaEmptyStateType.noConnection:
        return _ConnectionIllustration(isDark: isDark);
      case SwaEmptyStateType.generic:
        return _GenericIllustration(isDark: isDark);
    }
  }

  (IconData, String, String) _getContent(SwaEmptyStateType type) {
    switch (type) {
      case SwaEmptyStateType.noProperties:
        return (
          Icons.home_outlined,
          'Aucune propriété',
          'Commencez par ajouter votre première propriété pour la voir apparaître ici.',
        );
      case SwaEmptyStateType.noFavorites:
        return (
          Icons.favorite_border,
          'Aucun favori',
          'Ajoutez des propriétés à vos favoris pour les retrouver facilement.',
        );
      case SwaEmptyStateType.noVisits:
        return (
          Icons.calendar_today_outlined,
          'Aucune visite planifiée',
          'Planifiez une visite pour découvrir les propriétés qui vous intéressent.',
        );
      case SwaEmptyStateType.noSearchResults:
        return (
          Icons.search_off,
          'Aucun résultat',
          'Essayez de modifier vos critères de recherche pour trouver ce que vous cherchez.',
        );
      case SwaEmptyStateType.noNotifications:
        return (
          Icons.notifications_none,
          'Aucune notification',
          'Vous serez notifié ici des mises à jour importantes.',
        );
      case SwaEmptyStateType.noContracts:
        return (
          Icons.description_outlined,
          'Aucun contrat',
          'Vos contrats apparaîtront ici une fois signés.',
        );
      case SwaEmptyStateType.noAgents:
        return (
          Icons.person_outline,
          'Aucun agent',
          'Les agents immobiliers certifiés apparaîtront ici.',
        );
      case SwaEmptyStateType.noMessages:
        return (
          Icons.chat_bubble_outline,
          'Aucun message',
          'Commencez une conversation avec un agent ou un propriétaire.',
        );
      case SwaEmptyStateType.noConnection:
        return (
          Icons.wifi_off,
          'Pas de connexion',
          'Vérifiez votre connexion internet et réessayez.',
        );
      case SwaEmptyStateType.generic:
        return (
          Icons.inbox_outlined,
          'Rien à afficher',
          'Il n\'y a rien à montrer pour le moment.',
        );
    }
  }
}

/// Illustration pour propriétés
class _PropertyIllustration extends StatelessWidget {
  final bool isDark;

  const _PropertyIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: CustomPaint(
        painter: _PropertyIllustrationPainter(isDark: isDark),
      ),
    );
  }
}

class _PropertyIllustrationPainter extends CustomPainter {
  final bool isDark;

  _PropertyIllustrationPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? SwaTheme.primaryLight : SwaTheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = (isDark ? SwaTheme.primaryLight : SwaTheme.primary).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Maison stylisée
    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.5);
    path.lineTo(size.width * 0.5, size.height * 0.2);
    path.lineTo(size.width * 0.8, size.height * 0.5);
    path.lineTo(size.width * 0.8, size.height * 0.8);
    path.lineTo(size.width * 0.2, size.height * 0.8);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);

    // Porte
    final doorPath = Path();
    doorPath.moveTo(size.width * 0.42, size.height * 0.8);
    doorPath.lineTo(size.width * 0.42, size.height * 0.6);
    doorPath.lineTo(size.width * 0.58, size.height * 0.6);
    doorPath.lineTo(size.width * 0.58, size.height * 0.8);
    doorPath.close();

    canvas.drawPath(doorPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Illustration pour favoris
class _FavoriteIllustration extends StatelessWidget {
  final bool isDark;

  const _FavoriteIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: SwaAnimations.pulse(
        child: Icon(
          Icons.favorite_border,
          size: 80,
          color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
        ),
      ),
    );
  }
}

/// Illustration pour visites
class _VisitIllustration extends StatelessWidget {
  final bool isDark;

  const _VisitIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.event_busy,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour recherche
class _SearchIllustration extends StatelessWidget {
  final bool isDark;

  const _SearchIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.search_off,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour notifications
class _NotificationIllustration extends StatelessWidget {
  final bool isDark;

  const _NotificationIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.notifications_none,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour contrats
class _ContractIllustration extends StatelessWidget {
  final bool isDark;

  const _ContractIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.description_outlined,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour agents
class _AgentIllustration extends StatelessWidget {
  final bool isDark;

  const _AgentIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.person_outline,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour messages
class _MessageIllustration extends StatelessWidget {
  final bool isDark;

  const _MessageIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.chat_bubble_outline,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Illustration pour connexion
class _ConnectionIllustration extends StatelessWidget {
  final bool isDark;

  const _ConnectionIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: SwaAnimations.pulse(
        child: Icon(
          Icons.wifi_off,
          size: 80,
          color: SwaTheme.error,
        ),
      ),
    );
  }
}

/// Illustration générique
class _GenericIllustration extends StatelessWidget {
  final bool isDark;

  const _GenericIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Icon(
        Icons.inbox_outlined,
        size: 80,
        color: isDark ? SwaTheme.primaryLight : SwaTheme.primary,
      ),
    );
  }
}

/// Empty State compact pour listes
class SwaEmptyStateCompact extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onAction;
  final String? actionLabel;

  const SwaEmptyStateCompact({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(SwaTheme.spacingXl),
      child: SwaAnimations.fadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: SwaTheme.spacingMd),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: SwaTheme.spacingXs),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: SwaTheme.textTertiary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: SwaTheme.spacingMd),
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty State inline pour petits conteneurs
class SwaEmptyStateInline extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const SwaEmptyStateInline({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SwaTheme.spacingLg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 32,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: SwaTheme.spacingSm),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: SwaTheme.spacingSm),
              TextButton(
                onPressed: onRetry,
                child: const Text('Réessayer'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
