// Page d'accueil SWA Flutter — Riverpod + GoRouter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/swa_quick_actions.dart';
import '../widgets/swa_recent_properties.dart';
import '../widgets/swa_featured_properties.dart';

class SwaHomePage extends ConsumerWidget {
  const SwaHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(
      swaPropertiesProvider(
        const PropertySearchParams(sortBy: 'createdAt', sortOrder: 'desc', limit: 6),
      ),
    );
    final featuredAsync = ref.watch(
      swaPropertiesProvider(
        const PropertySearchParams(isPromoted: true, limit: 4),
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
            _buildQuickActions(),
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
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: SwaTheme.surface,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SWA',
              style: TextStyle(
                color: SwaTheme.textPrimary,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Immobilier Intelligent',
              style: TextStyle(
                color: SwaTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_outlined, color: SwaTheme.textPrimary),
          onPressed: () => context.push('/notifications'),
        ),
        IconButton(
          icon: Icon(Icons.add, color: SwaTheme.textPrimary),
          onPressed: () => context.push('/add-property'),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return SliverToBoxAdapter(
      child: SwaQuickActions(),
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
                      onPressed: () => context.go('/'),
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
      loading: () => const SliverToBoxAdapter(),
      error: (_, __) => const SliverToBoxAdapter(),
      data: (properties) {
        if (properties.isEmpty) return const SliverToBoxAdapter();
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Propriétés récentes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: Text('Voir tout', style: TextStyle(color: SwaTheme.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwaRecentProperties(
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
}
