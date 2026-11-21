// Widget actions rapides SWA
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../features/delivery/presentation/pages/swa_delivery_page.dart';
import '../../../features/cargo/presentation/pages/swa_cargo_page.dart';

class SwaQuickActions extends StatelessWidget {
  const SwaQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      SwaQuickAction(
        title: 'Rechercher',
        icon: Icons.search,
        color: SwaTheme.primary,
        onTap: () {
          context.go('/');
        },
      ),
      SwaQuickAction(
        title: 'Livraison',
        icon: Icons.motorcycle,
        color: SwaTheme.info,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const SwaDeliveryPage(),
            ),
          );
        },
      ),
      SwaQuickAction(
        title: 'Cargo',
        icon: Icons.local_shipping,
        color: SwaTheme.warning,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const SwaCargoPage(),
            ),
          );
        },
      ),
      SwaQuickAction(
        title: 'Favoris',
        icon: Icons.favorite_outline,
        color: SwaTheme.error,
        onTap: () {
          context.go('/favorites');
        },
      ),
      SwaQuickAction(
        title: 'Analytics',
        icon: Icons.analytics_outlined,
        color: SwaTheme.success,
        onTap: () {
          context.go('/analytics');
        },
      ),
    ];

    return SizedBox(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(
              right: index < actions.length - 1 ? 10 : 0,
            ),
            child: actions[index],
          );
        },
      ),
    );
  }
}

class SwaQuickAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const SwaQuickAction({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: SwaTheme.border,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: SwaTheme.textPrimary,
              size: 18,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w500,
                color: SwaTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// Widget actions rapides avec scroll horizontal
class SwaHorizontalQuickActions extends StatelessWidget {
  final List<SwaQuickActionData> actions;

  const SwaHorizontalQuickActions({
    super.key,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        itemBuilder: (context, index) {
          final action = actions[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index < actions.length - 1 ? 12 : 0,
            ),
            child: SwaQuickActionCard(
              title: action.title,
              subtitle: action.subtitle,
              icon: action.icon,
              color: action.color,
              onTap: action.onTap,
            ),
          );
        },
      ),
    );
  }
}

class SwaQuickActionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const SwaQuickActionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Padding(
          padding: SwaTheme.paddingMedium,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: SwaTheme.textTertiary,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SwaTheme.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: SwaTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SwaQuickActionData {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const SwaQuickActionData({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
