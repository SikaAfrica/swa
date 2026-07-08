// Page de notifications SWA — branchée sur swaNotificationsProvider (Riverpod)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: SwaTheme.background,
        appBar: AppBar(
          title: const Text('Notifications'),
          backgroundColor: SwaTheme.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Notifications'),
              Tab(text: 'Alertes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _NotificationListTab(
              provider: swaNotificationsProvider,
              emptyTitle: 'Aucune notification',
              emptySubtitle: 'Vous n\'avez pas encore de notifications.',
            ),
            _NotificationListTab(
              provider: swaAlertsProvider,
              emptyTitle: 'Aucune alerte',
              emptySubtitle: 'L\'équipe SIKA n\'a pas encore envoyé d\'alerte.',
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationListTab extends ConsumerWidget {
  final StateNotifierProvider<SwaNotificationsNotifier, AsyncValue<List<SwaNotification>>> provider;
  final String emptyTitle;
  final String emptySubtitle;

  const _NotificationListTab({
    required this.provider,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    return notificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _buildErrorState(ref, notifier),
      data: (notifications) {
        if (notifications.isEmpty) return _buildEmptyState(context);
        return RefreshIndicator(
          onRefresh: () => notifier.refresh(),
          child: ListView.builder(
            padding: SwaTheme.paddingMedium,
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              return NotificationCard(
                notification: n,
                onTap: () {
                  notifier.markAsRead(n.id);
                  ref.invalidate(swaUnreadCountProvider);
                  final conversationId = n.data?['conversation_id']?.toString();
                  if (conversationId != null && conversationId.isNotEmpty) {
                    context.push('/chat?id=$conversationId');
                    return;
                  }
                  final propertyId = n.data?['property_id']?.toString();
                  if (propertyId != null && propertyId.isNotEmpty) {
                    final visitId = n.data?['visit_id']?.toString();
                    if (visitId != null && visitId.isNotEmpty) {
                      context.push('/visits');
                    } else {
                      context.push('/property/$propertyId');
                    }
                  }
                },
                onDelete: () {
                  notifier.delete(n.id);
                  ref.invalidate(swaUnreadCountProvider);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildErrorState(WidgetRef ref, SwaNotificationsNotifier notifier) {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: SwaTheme.textTertiary),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Impossible de charger les notifications',
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => notifier.refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: SwaTheme.textTertiary),
            const SizedBox(height: 16),
            Text(
              emptyTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: SwaTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              emptySubtitle,
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final SwaNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: notification.isRead
            ? SwaTheme.surface
            : SwaTheme.primary.withValues(alpha: 0.05),
        borderRadius: SwaTheme.borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: SwaTheme.borderRadius,
          child: Padding(
            padding: SwaTheme.paddingMedium,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _typeColor().withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(_typeIcon(), color: _typeColor(), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
                                color: SwaTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: SwaTheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatTime(notification.createdAt),
                        style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(Icons.close, color: SwaTheme.textTertiary, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _typeColor() {
    switch (notification.type) {
      case 'property': return SwaTheme.success;
      case 'visit':    return SwaTheme.info;
      case 'price':    return SwaTheme.warning;
      case 'message':  return SwaTheme.primary;
      case 'new_favorite': return SwaTheme.warning;
      case 'new_review':   return SwaTheme.primary;
      case 'market_message': return SwaTheme.info;
      case 'new_order':      return SwaTheme.success;
      case 'order_placed':   return SwaTheme.success;
      case 'kyc_validated':  return SwaTheme.success;
      case 'kyc_rejected':   return SwaTheme.errorColor;
      case 'agent_activated': return SwaTheme.success;
      case 'subscription_created': return SwaTheme.primary;
      case 'sika_alert': return SwaTheme.warning;
      case 'admin_notification': return SwaTheme.info;
      case 'subscription_expired': return SwaTheme.errorColor;
      default:         return SwaTheme.textSecondary;
    }
  }

  IconData _typeIcon() {
    switch (notification.type) {
      case 'property': return Icons.home_outlined;
      case 'visit':    return Icons.calendar_today_outlined;
      case 'price':    return Icons.trending_down;
      case 'message':  return Icons.message_outlined;
      case 'new_favorite': return Icons.star_border;
      case 'new_review':   return Icons.rate_review_outlined;
      case 'market_message': return Icons.shopping_bag_outlined;
      case 'new_order':      return Icons.local_shipping_outlined;
      case 'order_placed':   return Icons.check_circle_outline;
      case 'kyc_validated':  return Icons.verified_user_outlined;
      case 'kyc_rejected':   return Icons.cancel_outlined;
      case 'agent_activated': return Icons.person_outline;
      case 'subscription_created': return Icons.card_membership_outlined;
      case 'sika_alert': return Icons.campaign_outlined;
      case 'admin_notification': return Icons.admin_panel_settings_outlined;
      case 'subscription_expired': return Icons.timer_off_outlined;
      default:         return Icons.notifications_outlined;
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
