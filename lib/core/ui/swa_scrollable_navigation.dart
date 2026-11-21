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
import '../providers/theme_provider.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/market/pages/market_page.dart';
import '../../features/visits/pages/visits_page.dart';
import '../../features/properties/pages/add_property_page.dart';
import '../providers/swa_access_provider.dart';
import '../../features/cargo/presentation/widgets/cargo_transport_form.dart';
import '../../features/cargo/presentation/providers/swa_cargo_provider.dart';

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
  bool _searchExpanded = false;
  bool _searchContentVisible = false;
  bool _hasText = false;
  bool _logoutConfirm = false;
  bool _isLoggingOut = false;
  Timer? _debounce;
  double _fabBottomOffset = 0.0;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _collapseSearch() {
    _debounce?.cancel();
    // Effacer la recherche active
    if (widget.currentIndex == 2) {
      ref.read(swaMarketSearchQueryProvider.notifier).state = '';
    } else {
      ref.read(swaSearchParamsProvider.notifier).state = const PropertySearchParams();
    }
    setState(() {
      _searchExpanded = false;
      _searchContentVisible = false;
      _hasText = false;
      _searchController.clear();
    });
    _searchFocus.unfocus();
  }

  void _onSearchChanged(String value) {
    setState(() => _hasText = value.trim().isNotEmpty);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final q = value.trim();
      if (widget.currentIndex == 2) {
        ref.read(swaMarketSearchQueryProvider.notifier).state = q;
      } else {
        ref.read(swaSearchParamsProvider.notifier).state = PropertySearchParams(query: q.isEmpty ? null : q);
      }
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    final q = value.trim();
    if (q.isEmpty) return;
    if (widget.currentIndex == 2) {
      ref.read(swaMarketSearchQueryProvider.notifier).state = q;
    } else {
      ref.read(swaSearchParamsProvider.notifier).state = PropertySearchParams(query: q);
    }
    setState(() {
      _searchExpanded = false;
      _searchContentVisible = false;
    });
    _searchFocus.unfocus();
  }

  bool get _isOnCargoPage {
    final location = GoRouterState.of(context).uri.path;
    return location.startsWith('/cargo');
  }

  void _handlePublish() {
    final isAuth = ref.read(authStateProvider).isAuthenticated;
    if (!isAuth) {
      context.push('/login');
      return;
    }

    // Si on est sur la page cargo, ouvrir le formulaire transport directement
    if (_isOnCargoPage) {
      _showCargoTransportForm();
      return;
    }

    final accessAsync = ref.read(swaAccessProvider);
    accessAsync.when(
      data: (access) {
        if (!access.canPublish) {
          _showAccessDenied();
          return;
        }
        if (widget.currentIndex == 2) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const MarketAddItemSheet(),
          );
        } else {
          context.push('/add-property');
        }
      },
      loading: () {
        ref.read(swaAccessProvider.future).then((access) {
          if (!mounted) return;
          if (!access.canPublish) {
            _showAccessDenied();
          } else if (widget.currentIndex == 2) {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const MarketAddItemSheet(),
            );
          } else {
            context.push('/add-property');
          }
        });
      },
      error: (_, __) => _showAccessDenied(),
    );
  }

  void _showCargoTransportForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SwaTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => CargoTransportForm(
        onSubmit: ({
          required String pickupAddress,
          required String deliveryAddress,
          required String cargoType,
          required String description,
          double weight = 0.0,
          double volume = 0.0,
          String priority = 'normal',
          String? specialInstructions,
          double estimatedValue = 0.0,
        }) async {
          final createParams = {
            'pickup_address': pickupAddress,
            'delivery_address': deliveryAddress,
            'cargo_type': cargoType,
            'description': description,
            'weight': weight,
            'volume': volume,
            'priority': priority,
            if (specialInstructions != null) 'special_instructions': specialInstructions,
            'estimated_value': estimatedValue,
          };
          await ref.read(createCargoTransportProvider(createParams).future);
          if (mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Transport créé avec succès !'),
                backgroundColor: SwaTheme.success,
              ),
            );
            ref.invalidate(activeCargoTransportsProvider);
          }
        },
      ),
    );
  }

  void _showAccessDenied() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.red[400]),
            const SizedBox(width: 10),
            const Text('Accès restreint'),
          ],
        ),
        content: const Text(
          "Pour publier dans SWA, vous devez être owner d'un espace SWA, "
          "membre d'une équipe SWA, ou membre de l'équipe Sîka.\n\n"
          "Contactez un administrateur pour obtenir l'accès.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  void _showSearchSheet() {
    final isMarket = widget.currentIndex == 2;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SwaSearchSheet(isMarket: isMarket),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(swaUnreadCountProvider).whenOrNull(data: (v) => v) ?? 0;
    final isMarket = widget.currentIndex == 2;
    final hint = isMarket ? 'Rechercher un article...' : 'Rechercher une propriété...';

    final screenHeight = MediaQuery.of(context).size.height;
    final maxFabOffset = screenHeight - 180;

    return Scaffold(
      key: _scaffoldKey,
      body: widget.child,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: GestureDetector(
        onHorizontalDragEnd: (_) => _collapseSearch(),
        onVerticalDragUpdate: !_searchExpanded
            ? (details) {
                setState(() {
                  _fabBottomOffset = (_fabBottomOffset - details.delta.dy).clamp(0.0, maxFabOffset);
                });
              }
            : null,
        onVerticalDragEnd: _searchExpanded ? (_) => _collapseSearch() : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          margin: EdgeInsets.only(bottom: _fabBottomOffset),
          height: 40,
          width: _searchExpanded ? MediaQuery.of(context).size.width - 32 : 40,
          onEnd: () {
            if (_searchExpanded && !_searchContentVisible) {
              setState(() => _searchContentVisible = true);
              WidgetsBinding.instance.addPostFrameCallback((_) => _searchFocus.requestFocus());
            }
          },
          decoration: BoxDecoration(
            color: _searchExpanded ? Colors.white.withOpacity(0.92) : SwaTheme.primary,
            borderRadius: BorderRadius.circular(_searchExpanded ? 24 : 28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_searchExpanded ? 0.15 : 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_searchExpanded ? 24 : 28),
            child: _searchContentVisible
                ? Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(Icons.search, color: SwaTheme.primary, size: 18),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          textInputAction: TextInputAction.search,
                          onChanged: _onSearchChanged,
                          onSubmitted: _submitSearch,
                          style: const TextStyle(color: Colors.black87, fontSize: 14),
                          cursorColor: Colors.black54,
                          decoration: InputDecoration(
                            hintText: hint,
                            hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _hasText
                            ? () => _submitSearch(_searchController.text)
                            : _collapseSearch,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _hasText
                                ? Icon(Icons.check_circle, color: SwaTheme.primary, size: 20, key: const ValueKey('check'))
                                : Icon(Icons.close, color: SwaTheme.primary, size: 18, key: const ValueKey('close')),
                          ),
                        ),
                      ),
                    ],
                  )
                : InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () {
                      setState(() {
                        _searchExpanded = true;
                        _fabBottomOffset = 0.0;
                      });
                    },
                    child: const Center(child: Icon(Icons.search, color: Colors.white, size: 22)),
                  ),
          ),
        ),
      ),
      bottomNavigationBar: SwaBottomNavigation(
        currentIndex: widget.currentIndex,
        onTap: widget.onIndexChanged,
        onPlusPress: () => _scaffoldKey.currentState?.openEndDrawer(),
        onNotificationPress: () {
          ref.invalidate(swaNotificationsProvider);
          ref.invalidate(swaAlertsProvider);
          ref.invalidate(swaUnreadCountProvider);
          _scaffoldKey.currentState?.openDrawer();
        },
        onPublishPress: () => _handlePublish(),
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
                            onPressed: () {
                              ref.read(swaNotificationsProvider.notifier).markAllAsRead();
                              ref.invalidate(swaUnreadCountProvider);
                            },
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
                                    onTap: () {
                                      ref.read(swaNotificationsProvider.notifier).markAsRead(n.id);
                                      ref.invalidate(swaUnreadCountProvider);
                                      Navigator.of(context).maybePop();
                                      final conversationId = n.data?['conversation_id']?.toString();
                                      if (conversationId != null && conversationId.isNotEmpty) {
                                        WidgetsBinding.instance.addPostFrameCallback((_) {
                                          context.push('/chat?id=$conversationId');
                                        });
                                        return;
                                      }
                                      final propertyId = n.data?['property_id']?.toString();
                                      if (propertyId != null && propertyId.isNotEmpty) {
                                        final visitId = n.data?['visit_id']?.toString();
                                        if (visitId != null && visitId.isNotEmpty) {
                                          WidgetsBinding.instance.addPostFrameCallback((_) {
                                            context.push('/visits');
                                          });
                                        } else {
                                          WidgetsBinding.instance.addPostFrameCallback((_) {
                                            context.push('/property/$propertyId');
                                          });
                                        }
                                      }
                                    },
                                    onDelete: () {
                                      ref.read(swaNotificationsProvider.notifier).delete(n.id);
                                      ref.invalidate(swaUnreadCountProvider);
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                      // ─── Onglet Alertes SIKA ────────────────────────────────────
                      Consumer(
                        builder: (ctx, ref, _) {
                          final alertsAsync = ref.watch(swaAlertsProvider);
                          return alertsAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const Center(child: Text('Erreur de chargement')),
                            data: (alerts) {
                              if (alerts.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.notifications_active_outlined, size: 48, color: SwaTheme.textTertiary),
                                      const SizedBox(height: 12),
                                      Text('Aucune alerte',
                                          style: TextStyle(color: SwaTheme.textSecondary, fontSize: 14)),
                                    ],
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                itemCount: alerts.length,
                                itemBuilder: (context, index) {
                                  final n = alerts[index];
                                  return NotificationCard(
                                    notification: n,
                                    onTap: () => ref.read(swaAlertsProvider.notifier).markAsRead(n.id),
                                    onDelete: () => ref.read(swaAlertsProvider.notifier).delete(n.id),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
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
              // En-tête fixe
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Mon espace', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search, size: 20),
                      tooltip: 'Rechercher',
                      onPressed: () {
                        Navigator.of(context).maybePop();
                        WidgetsBinding.instance.addPostFrameCallback((_) => _showSearchSheet());
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Liste scrollable
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.calendar_today_outlined, color: Colors.blue, size: 20),
                      title: const Text('Mes visites', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blue, fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/visits'); },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.favorite, color: SwaTheme.primary, size: 20),
                      title: Text('Mes favoris', style: TextStyle(fontWeight: FontWeight.w600, color: SwaTheme.primary, fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/favorites'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.analytics, color: SwaTheme.primary, size: 20),
                      title: Text('Statistiques', style: TextStyle(fontWeight: FontWeight.w600, color: SwaTheme.primary, fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/analytics'); },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.person_outline, size: 20),
                      title: const Text('Mon profil', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/profile'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.workspace_premium_outlined, size: 20),
                      title: const Text('Abonnement', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/subscription'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.notifications_active_outlined, size: 20),
                      title: const Text('Mes alertes', style: TextStyle(fontSize: 13)),
                      onTap: () {
                        Navigator.of(context).maybePop();
                        WidgetsBinding.instance.addPostFrameCallback((_) => _scaffoldKey.currentState?.openDrawer());
                      },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.bar_chart_outlined, size: 20),
                      title: const Text('Rapports de marché', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/reports'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.support_agent_outlined, size: 20),
                      title: const Text('Support', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/support'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.description_outlined, size: 20),
                      title: const Text('Contrats', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/contracts'); },
                    ),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.workspace_premium_outlined, size: 20),
                      title: const Text('Devenir Agent', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/agent-onboarding'); },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.settings_outlined, size: 20),
                      title: const Text('Paramètres', style: TextStyle(fontSize: 13)),
                      onTap: () { Navigator.of(context).maybePop(); context.push('/settings'); },
                    ),
                  ],
                ),
              ),
              // Déconnexion — épinglé en bas
              const Divider(height: 1),
              // Switch mode sombre/clair
              Consumer(
                builder: (context, ref, _) {
                  final isDark = ref.watch(isDarkModeProvider);
                  return SwitchListTile(
                    dense: true,
                    secondary: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      size: 20,
                      color: SwaTheme.primary,
                    ),
                    title: Text(
                      isDark ? 'Mode sombre' : 'Mode clair',
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: isDark,
                    onChanged: (value) {
                      final notifier = ref.read(themeProvider.notifier);
                      notifier.toggleTheme();
                    },
                  );
                },
              ),
              const Divider(height: 1),
              if (!_logoutConfirm)
                ListTile(
                  dense: true,
                  leading: Icon(Icons.logout, color: SwaTheme.error, size: 20),
                  title: Text('Déconnexion', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.error)),
                  onTap: () => setState(() => _logoutConfirm = true),
                )
              else
                Container(
                  color: SwaTheme.error.withOpacity(0.06),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Voulez-vous vous déconnecter ?',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: SwaTheme.error)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _logoutConfirm = false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SwaTheme.textSecondary,
                                side: BorderSide(color: SwaTheme.border),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Non', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoggingOut ? null : () async {
                                if (_isLoggingOut) return;
                                setState(() => _isLoggingOut = true);
                                await ref.read(authStateProvider.notifier).logout();
                                if (mounted) setState(() => _isLoggingOut = false);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SwaTheme.error,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: const Text('Oui, quitter', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
/// Index: 0 = Maison, 1 = Publier (action), 2 = Market
class SwaNavConfig {
  static const List<SwaNavItem> navItems = [
    SwaNavItem(
      label: 'Maison',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      route: '/',
    ),
    SwaNavItem(
      label: 'Publier',
      icon: Icons.add_circle_outline,
      activeIcon: Icons.add_circle,
      route: '',
    ),
    SwaNavItem(
      label: 'Market',
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront,
      route: '/market',
    ),
  ];
}

/// Delegate générique réutilisable pour SliverPersistentHeader hauteur fixe
class SwaHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  const SwaHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(SwaHeaderDelegate old) => old.child != child || old.height != height;
}

/// Sheet de recherche dynamique (propriété ou article market)
class _SwaSearchSheet extends StatefulWidget {
  final bool isMarket;
  const _SwaSearchSheet({required this.isMarket});

  @override
  State<_SwaSearchSheet> createState() => _SwaSearchSheetState();
}

class _SwaSearchSheetState extends State<_SwaSearchSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSubmit(String value) {
    if (value.trim().isEmpty) return;
    Navigator.of(context).pop();
    if (widget.isMarket) {
      // Recherche dans market — passer query à MarketPage via route
      context.push('/market?q=${Uri.encodeComponent(value.trim())}');
    } else {
      context.push('/search?q=${Uri.encodeComponent(value.trim())}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.isMarket ? 'Rechercher un article...' : 'Rechercher une propriété...';
    final title = widget.isMarket ? 'Rechercher dans Market' : 'Rechercher une propriété';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36, height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _onSubmit,
                  decoration: InputDecoration(
                    hintText: hint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 18),
                      onPressed: () => _onSubmit(_controller.text),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
