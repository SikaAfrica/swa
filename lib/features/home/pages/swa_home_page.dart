// Page d'accueil SWA Flutter — Riverpod + GoRouter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/ui/swa_scrollable_navigation.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/swa_quick_actions.dart';
import '../widgets/swa_featured_properties.dart';
import '../widgets/swa_property_card.dart';
import '../widgets/swa_properties_fullscreen_modal.dart';

class SwaHomePage extends ConsumerStatefulWidget {
  const SwaHomePage({super.key});

  @override
  ConsumerState<SwaHomePage> createState() => _SwaHomePageState();
}

class _SwaHomePageState extends ConsumerState<SwaHomePage> {
  String _selectedCategory = 'all';

  final _categories = [
    {'id': 'all', 'label': 'Tous', 'icon': Icons.grid_view},
    {'id': 'rent', 'label': 'À louer', 'icon': Icons.home_work_outlined},
    {'id': 'sale', 'label': 'À vendre', 'icon': Icons.sell_outlined},
    {'id': 'land', 'label': 'Terrain', 'icon': Icons.landscape_outlined},
    {'id': 'construction', 'label': 'Construction', 'icon': Icons.construction_outlined},
    {'id': 'delivery', 'label': 'Livraison', 'icon': Icons.motorcycle},
    {'id': 'cargo', 'label': 'Cargo', 'icon': Icons.local_shipping_outlined},
  ];

  PropertySearchParams _getSearchParams({String? query}) {
    switch (_selectedCategory) {
      case 'rent':
        return PropertySearchParams(transaction: PropertyTransaction.rent, limit: 20, query: query);
      case 'sale':
        return PropertySearchParams(transaction: PropertyTransaction.sale, limit: 20, query: query);
      case 'land':
        return PropertySearchParams(type: PropertyType.land, limit: 20, query: query);
      case 'construction':
        return PropertySearchParams(type: PropertyType.commercial, limit: 20, query: query);
      default:
        return PropertySearchParams(limit: 20, query: query);
    }
  }

  void _handleCategoryTap(String categoryId) {
    if (categoryId == 'delivery') {
      context.push('/delivery');
    } else if (categoryId == 'cargo') {
      context.push('/cargo');
    } else {
      setState(() => _selectedCategory = categoryId);
    }
  }

  void _openFullScreenModal(
    BuildContext context, {
    required String title,
    required List<Property> properties,
  }) {
    showDialog(
      context: context,
      builder: (context) => SwaPropertiesFullScreenModal(
        title: title,
        properties: properties,
        onPropertyTap: (p) => context.push('/property/${p.id}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(swaSearchParamsProvider).query;
    final recentAsync = ref.watch(swaPropertiesProvider(_getSearchParams(query: searchQuery)));
    final featuredAsync = ref.watch(
      swaPropertiesProvider(
        PropertySearchParams(isPromoted: true, limit: 4, query: searchQuery),
      ),
    );

    return Scaffold(
      backgroundColor: SwaTheme.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(swaPropertiesProvider);
        },
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            _buildCategoryBar(),
            _buildFeaturedSection(context, featuredAsync),
            _buildRecentSection(context, recentAsync),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: false,
      floating: true,
      snap: false,
      toolbarHeight: 66,
      backgroundColor: SwaTheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Image.asset(
        'assets/images/logo.png',
        height: 64,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text('SWA', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      actions: const [],
    );
  }

  Widget _buildCategoryBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: SwaHeaderDelegate(
        height: 61,
        child: Container(
          color: SwaTheme.surface,
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final selected = _selectedCategory == cat['id'];
                    return GestureDetector(
                      onTap: () => _handleCategoryTap(cat['id'] as String),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            cat['icon'] as IconData,
                            size: 22,
                            color: selected ? SwaTheme.primary : SwaTheme.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat['label'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? SwaTheme.primary : SwaTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Divider(height: 1, thickness: 1, color: SwaTheme.border),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection(BuildContext context, AsyncValue<List<Property>> async) {
    return async.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(),
      data: (properties) {
        if (properties.isEmpty) return const SliverToBoxAdapter();
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Propriétés en vedette',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openFullScreenModal(
                        context,
                        title: 'Propriétés en vedette',
                        properties: properties,
                      ),
                      child: Text('Voir tout', style: TextStyle(color: SwaTheme.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwaFeaturedProperties(
                  properties: properties,
                  onPropertyTap: (p) => context.push('/property/${p.id}'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentSection(BuildContext context, AsyncValue<List<Property>> async) {
    return async.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('Erreur de chargement')),
        ),
      ),
      data: (properties) {
        if (properties.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.home_outlined, size: 48, color: SwaTheme.textTertiary),
                    const SizedBox(height: 12),
                    Text('Aucune propriété dans cette catégorie',
                        style: TextStyle(color: SwaTheme.textSecondary)),
                  ],
                ),
              ),
            ),
          );
        }

        // Grouper par ancienneté
        final now = DateTime.now();
        final recent = <Property>[]; // < 24h
        final days = <Property>[]; // 1-7 jours
        final weeks = <Property>[]; // 1-4 semaines
        final months = <Property>[]; // 1-12 mois
        final older = <Property>[]; // > 1 an

        for (final p in properties) {
          final diff = now.difference(p.createdAt ?? DateTime(2000));
          if (diff.inHours < 24) {
            recent.add(p);
          } else if (diff.inDays < 7) {
            days.add(p);
          } else if (diff.inDays < 30) {
            weeks.add(p);
          } else if (diff.inDays < 365) {
            months.add(p);
          } else {
            older.add(p);
          }
        }

        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec "Voir tout"
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Propriétés',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openFullScreenModal(
                        context,
                        title: 'Toutes les propriétés',
                        properties: properties,
                      ),
                      child: Text('Voir tout', style: TextStyle(color: SwaTheme.primary)),
                    ),
                  ],
                ),
              ),

              // === RÉCENT (< 24h) — Scroll horizontal 80% ===
              if (recent.isNotEmpty) ...[
                _buildTimeGroupHeader('Récent'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: recent.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: MediaQuery.of(context).size.width * 0.80,
                        margin: const EdgeInsets.only(right: 8),
                        child: SwaPropertyCard(
                          property: recent[index],
                          onTap: () => context.push('/property/${recent[index].id}'),
                          isCompact: false,
                        ),
                      );
                    },
                  ),
                ),
              ],

              // === IL Y A QUELQUES JOURS (1-7j) — Scroll horizontal 80% ===
              if (days.isNotEmpty) ...[
                _buildTimeGroupHeader('Il y a quelques jours'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: days.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: MediaQuery.of(context).size.width * 0.80,
                        margin: const EdgeInsets.only(right: 8),
                        child: SwaPropertyCard(
                          property: days[index],
                          onTap: () => context.push('/property/${days[index].id}'),
                          isCompact: false,
                        ),
                      );
                    },
                  ),
                ),
              ],

              // === IL Y A X SEMAINES (1-4 sem) — Grille 2 colonnes ===
              if (weeks.isNotEmpty) ...[
                _buildTimeGroupHeader('Il y a une semaine'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: weeks.length,
                    itemBuilder: (context, index) {
                      return SwaPropertyCard(
                        property: weeks[index],
                        onTap: () => context.push('/property/${weeks[index].id}'),
                        isCompact: true,
                        showActions: false,
                      );
                    },
                  ),
                ),
              ],

              // === PLUS D'UN MOIS (1-12 mois) — Grille 2 colonnes ===
              if (months.isNotEmpty) ...[
                _buildTimeGroupHeader('Plus d\'un mois'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      return SwaPropertyCard(
                        property: months[index],
                        onTap: () => context.push('/property/${months[index].id}'),
                        isCompact: true,
                        showActions: false,
                      );
                    },
                  ),
                ),
              ],

              // === PLUS D'UN AN — Grille 2 colonnes ===
              if (older.isNotEmpty) ...[
                _buildTimeGroupHeader('Plus d\'un an'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: older.length,
                    itemBuilder: (context, index) {
                      return SwaPropertyCard(
                        property: older[index],
                        onTap: () => context.push('/property/${older[index].id}'),
                        isCompact: true,
                        showActions: false,
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimeGroupHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 20, bottom: 0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: SwaTheme.textSecondary,
        ),
      ),
    );
  }
}


