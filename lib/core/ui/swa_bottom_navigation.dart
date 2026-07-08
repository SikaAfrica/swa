// Navigation bottom pour SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/swa_theme.dart';
import '../providers/swa_access_provider.dart';

/// Navigation bottom SWA : Maison | Publier | Market
/// currentIndex: 0 = Maison, 1 = Publier (action), 2 = Market
class SwaBottomNavigation extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback? onPlusPress;
  final VoidCallback? onNotificationPress;
  final VoidCallback? onSearchPress;
  final VoidCallback? onPublishPress;
  final int unreadCount;
  
  const SwaBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onPlusPress,
    this.onNotificationPress,
    this.onSearchPress,
    this.onPublishPress,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessAsync = ref.watch(swaAccessProvider);
    final canPublish = accessAsync.whenOrNull(data: (a) => a.canPublish) ?? false;
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        border: Border(top: BorderSide(color: SwaTheme.border, width: 1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // Gauche : notifications
              _buildNotificationButton(context),
              // Centre : 3 onglets
              Expanded(
                child: Row(
                  children: [
                    // Maison
                    Expanded(child: _buildNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Maison', index: 0)),
                    // Publier (bouton action central)
                    Expanded(child: _buildPublishButton(context, canPublish: canPublish)),
                    // Market
                    Expanded(child: _buildNavItem(icon: Icons.storefront_outlined, activeIcon: Icons.storefront, label: 'Market', index: 2)),
                  ],
                ),
              ),
              // Droite : sidebar droit (menu)
              _buildPlusButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return GestureDetector(
      onTap: onNotificationPress,
      child: SizedBox(
        width: 52,
        height: 64,
        child: Stack(
          children: [
            Center(child: Icon(Icons.notifications_outlined, size: 22, color: SwaTheme.textSecondary)),
            if (unreadCount > 0)
              Positioned(
                top: 12, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(color: SwaTheme.error, borderRadius: BorderRadius.circular(10)),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlusButton(BuildContext context) {
    return GestureDetector(
      onTap: onPlusPress,
      child: SizedBox(
        width: 52,
        height: 64,
        child: Center(child: Icon(Icons.menu_outlined, size: 20, color: SwaTheme.textSecondary)),
      ),
    );
  }

  Widget _buildPublishButton(BuildContext context, {required bool canPublish}) {
    final color = canPublish ? SwaTheme.primary : SwaTheme.textTertiary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canPublish ? onPublishPress : null,
      child: Opacity(
        opacity: canPublish ? 1.0 : 0.45,
        child: Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: canPublish
                      ? [BoxShadow(color: SwaTheme.primary.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))]
                      : [],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 3),
              Text('Publier', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color, height: 1.0)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required IconData activeIcon, required String label, required int index}) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Container(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected ? SwaTheme.primary.withOpacity(0.1) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(isSelected ? activeIcon : icon, color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary, size: 24),
            ),
            const SizedBox(height: 1),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary, height: 1.0)),
          ],
        ),
      ),
    );
  }
}
