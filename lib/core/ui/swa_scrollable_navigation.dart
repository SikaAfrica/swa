// Navigation scrollable pour SWA - utilise AppBottomNavBar
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/swa_theme.dart';
import 'swa_bottom_navigation.dart';
import '../config/swa_environment.dart';
import '../models/swa_models.dart';
import '../providers/swa_providers.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/market/pages/market_page.dart';
import '../../features/alerts/widgets/alerts_panel.dart';

/// Widget de navigation scrollable pour SWA
class SwaScrollableNavigation extends ConsumerStatefulWidget {
  final Widget child;
  final int currentIndex;
  final Function(int) onIndexChanged;
  final List<SwaNavItem> navItems;

  const SwaScrollableNavigation({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.navItems,
  });

  @override
  ConsumerState<SwaScrollableNavigation> createState() => _SwaScrollableNavigationState();
}

class _SwaScrollableNavigationState extends ConsumerState<SwaScrollableNavigation> {
  static final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _searchOpen = false;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (!_searchOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _searchFocus.requestFocus());
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final q = value.trim();
      if (widget.currentIndex == 1) {
        ref.read(swaVisitSearchQueryProvider.notifier).state = q;
      } else {
        ref.read(swaSearchParamsProvider.notifier).state =
            PropertySearchParams(query: q.isEmpty ? null : q);
      }
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    final q = value.trim();
    setState(() => _searchOpen = false);
    _searchController.clear();
    if (widget.currentIndex == 1) {
      context.go('/visits?q=${Uri.encodeComponent(q)}');
    } else {
      context.go('/?q=${Uri.encodeComponent(q)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(swaNotificationsProvider).whenOrNull(
          data: (list) => list.where((n) => !n.isRead).length,
        ) ?? 0;
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    final isVisits = widget.currentIndex == 1;
    final isMarket = widget.currentIndex == 2;
    return Scaffold(
      key: _scaffoldKey,
      body: Stack(
        children: [
          widget.child,
          Positioned(
            left: 16, right: 16,
            bottom: keyboardInset + 80,
            child: IgnorePointer(
              ignoring: !_searchOpen,
              child: AnimatedOpacity(
                opacity: _searchOpen ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: AnimatedSlide(
                  offset: _searchOpen ? Offset.zero : const Offset(0, 1.5),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeInOutCubic,
                  child: GestureDetector(
                    onVerticalDragUpdate: (details) {
                      if (details.delta.dy > 1) {
                        _searchFocus.unfocus();
                        setState(() {
                          _searchOpen = false;
                          _searchController.clear();
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              textInputAction: TextInputAction.search,
                              onChanged: _onSearchChanged,
                              onSubmitted: _submitSearch,
                              decoration: InputDecoration(
                                hintText: isVisits ? 'Rechercher une visite...' : isMarket ? 'Rechercher un article, matériau...' : 'Rechercher une propriété...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: true,
                                fillColor: Colors.transparent,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _submitSearch(_searchController.text),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              child: const Text('Go', style: TextStyle(color: Color(0xFF1A73E8), fontWeight: FontWeight.w700, fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 24, right: 0),
        child: FloatingActionButton(
          heroTag: 'search_fab',
          onPressed: _toggleSearch,
          backgroundColor: Colors.transparent,
          foregroundColor: SwaTheme.primary,
          elevation: 0,
          highlightElevation: 0,
          shape: const CircleBorder(),
          child: Icon(Icons.search, color: SwaTheme.primary, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: SwaBottomNavigation(
        currentIndex: widget.currentIndex,
        onTap: widget.onIndexChanged,
        onPlusPress: () => _scaffoldKey.currentState?.openEndDrawer(),
        onNotificationPress: () => _scaffoldKey.currentState?.openDrawer(),
        onPublishPress: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const MarketAddItemSheet(),
        ),
        unreadCount: unread,
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: SafeArea(
          child: DefaultTabController(
            length: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Centre de notifications',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Consumer(
                        builder: (ctx, ref, _) {
                          final hasUnread = ref.watch(swaNotificationsProvider).whenOrNull(
                                data: (list) => list.any((n) => !n.isRead),
                              ) ?? false;
                          if (!hasUnread) return const SizedBox.shrink();
                          return TextButton(
                            onPressed: () => ref.read(swaNotificationsProvider.notifier).markAllAsRead(),
                            child: Text('Tout lire', style: TextStyle(color: SwaTheme.primary, fontSize: 12)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                TabBar(
                  labelColor: SwaTheme.primary,
                  unselectedLabelColor: SwaTheme.textSecondary,
                  indicatorColor: SwaTheme.primary,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(icon: Icon(Icons.notifications_outlined, size: 18), text: 'Notifications'),
                    Tab(icon: Icon(Icons.notifications_active_outlined, size: 18), text: 'Alertes'),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: TabBarView(
                    children: [
                      // ─── Onglet Notifications ─────────────────────────────
                      Consumer(
                        builder: (ctx, ref, _) {
                          final notificationsAsync = ref.watch(swaNotificationsProvider);
                          return notificationsAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const Center(child: Text('Erreur de chargement')),
                            data: (notifications) {
                              if (notifications.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.notifications_none, size: 48, color: SwaTheme.textTertiary),
                                      const SizedBox(height: 12),
                                      Text('Aucune notification',
                                          style: TextStyle(color: SwaTheme.textSecondary, fontSize: 14)),
                                    ],
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                itemCount: notifications.length,
                                itemBuilder: (context, index) {
                                  final n = notifications[index];
                                  return NotificationCard(
                                    notification: n,
                                    onTap: () => ref.read(swaNotificationsProvider.notifier).markAsRead(n.id),
                                    onDelete: () => ref.read(swaNotificationsProvider.notifier).delete(n.id),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                      // ─── Onglet Alertes ────────────────────────────────────
                      const AlertsPanel(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      endDrawer: Drawer(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'Mon espace',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('Mes favoris'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/favorites');
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Mon profil'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Abonnement'),
                subtitle: const Text('Gérer mon abonnement SWA'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/subscription');
                },
              ),
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Mes alertes'),
                subtitle: const Text('Alertes nouvelles propriétés'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scaffoldKey.currentState?.openDrawer();
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart_outlined),
                title: const Text('Rapports de marché'),
                subtitle: const Text('Statistiques et tendances — Pro'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/reports');
                },
              ),
              ListTile(
                leading: const Icon(Icons.support_agent_outlined),
                title: const Text('Support'),
                subtitle: const Text('Messagerie & tickets'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/support');
                },
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Contrats'),
                subtitle: const Text('Gestion des contrats immobiliers'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/contracts');
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics_outlined),
                title: const Text('Statistiques'),
                subtitle: const Text('Analytics de vos performances'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/analytics');
                },
              ),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Devenir Agent'),
                subtitle: const Text('Inscription agent immobilier'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/agent-onboarding');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Paramètres'),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.push('/settings');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }


}

/// Modèle pour les éléments de navigation SWA
class SwaNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const SwaNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}

/// Configuration de navigation SWA
class SwaNavConfig {
  static const List<SwaNavItem> navItems = [
    SwaNavItem(
      label: 'Visites',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today,
      route: '/visits',
    ),
    SwaNavItem(
      label: 'Market',
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront,
      route: '/market',
    ),
  ];
}

/// Widget de section scrollable horizontale pour SWA
class SwaHorizontalScrollableSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final double itemWidth;
  final double itemHeight;
  final EdgeInsets padding;
  final bool showTitle;

  const SwaHorizontalScrollableSection({
    super.key,
    required this.title,
    required this.children,
    this.itemWidth = 120,
    this.itemHeight = 100,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre de la section
        if (showTitle && title.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // Liste scrollable horizontalement
        SizedBox(
          height: itemHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: padding,
            itemCount: children.length,
            itemBuilder: (context, index) {
              return Container(
                width: itemWidth,
                margin: const EdgeInsets.only(right: 12),
                child: children[index],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Widget pour les cartes d'action rapide SWA
class SwaActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isCompact;

  const SwaActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isCompact ? 40 : 48,
              height: isCompact ? 40 : 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.1),
              ),
              child: Icon(
                icon,
                color: color,
                size: isCompact ? 20 : 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: isCompact ? 10 : 12,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget pour les cartes de propriété scrollables SWA
class SwaScrollablePropertyCard extends StatelessWidget {
  final String title;
  final String price;
  final String location;
  final String imageUrl;
  final VoidCallback onTap;
  final double width;

  const SwaScrollablePropertyCard({
    super.key,
    required this.title,
    required this.price,
    required this.location,
    required this.imageUrl,
    required this.onTap,
    this.width = 200,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                image: DecorationImage(
                  image: NetworkImage(SwaAppConfig.mediaUrl(imageUrl)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Contenu
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: SwaTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location,
                    style: TextStyle(
                      fontSize: 12,
                      color: SwaTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
