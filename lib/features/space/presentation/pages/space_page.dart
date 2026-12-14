// Page de l'espace (agent) SWA qui a publié un bien, avec accent sur le bien cliqué
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/models/swa_models.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../../../core/config/swa_environment.dart';
import '../widgets/visite_en_ligne_sheet.dart';
import '../../../../core/widgets/agent_online_badge.dart';
import '../../../../core/widgets/swa_refresh_indicator.dart';

class SpacePage extends ConsumerWidget {
  final String agentId;
  final String? highlightPropertyId;

  const SpacePage({super.key, required this.agentId, this.highlightPropertyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentAsync = ref.watch(swaAgentByIdProvider(agentId));

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Espace immobilier'),
        backgroundColor: SwaTheme.surface,
        foregroundColor: SwaTheme.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SwaRefreshIndicator(
        onRefresh: () async {
          ref.invalidate(swaAgentByIdProvider(agentId));
          ref.invalidate(swaPropertiesProvider);
          if (highlightPropertyId != null && highlightPropertyId!.isNotEmpty) {
            ref.invalidate(swaPropertyProvider(highlightPropertyId!));
          }
        },
        child: agentAsync.when(
          loading: () =>
              _scrollable(const Center(child: CircularProgressIndicator())),
          error: (e, _) =>
              _scrollable(_buildErrorState(context, ref, e.toString())),
          data: (agentMap) {
            Agent? agent;
            if (agentMap != null) {
              try {
                agent = Agent.fromJson(agentMap);
              } catch (_) {}
            }

            // Les biens sont stockés avec agent_id = user_id de l'agent.
            // On utilise user_id s'il est disponible, sinon agentId en fallback.
            final filterAgentId =
                (agentMap != null &&
                    agentMap['user_id'] != null &&
                    (agentMap['user_id'] as String).isNotEmpty)
                ? agentMap['user_id'] as String
                : agentId;

            final propertiesAsync = ref.watch(
              swaPropertiesProvider(
                PropertySearchParams(agentId: filterAgentId),
              ),
            );

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAgentCard(context, agent),
                  const SizedBox(height: 24),
                  if (highlightPropertyId != null &&
                      highlightPropertyId!.isNotEmpty) ...[
                    Text(
                      'Bien sélectionné',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildHighlightedProperty(context, ref),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    'Biens de cet espace',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SwaTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPropertiesList(context, ref, propertiesAsync),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Rend un état non-scrollable compatible avec le pull-to-refresh.
  Widget _scrollable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: SwaTheme.textTertiary),
          const SizedBox(height: 16),
          Text(
            msg,
            style: TextStyle(color: SwaTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(swaAgentByIdProvider(agentId)),
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentCard(BuildContext context, Agent? agent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: SwaTheme.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: SwaTheme.primary.withOpacity(0.15),
                    backgroundImage:
                        (agent?.avatar != null && agent!.avatar!.isNotEmpty)
                        ? NetworkImage(SwaAppConfig.mediaUrl(agent.avatar!))
                        : null,
                    child: (agent?.avatar == null || agent!.avatar!.isEmpty)
                        ? Icon(
                            Icons.business_rounded,
                            size: 36,
                            color: SwaTheme.primary,
                          )
                        : null,
                  ),
                  if (agent != null)
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: AgentOnlineBadge(
                        agentId: agent.id,
                        style: BadgeStyle.dot,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      agent?.name ?? 'Agent immobilier',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (agent != null)
                      AgentOnlineBadge(
                        agentId: agent.id,
                        style: BadgeStyle.pill,
                      )
                    else if (agent?.email != null)
                      Text(
                        agent!.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SwaTheme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (agent?.phone != null && agent!.phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: SwaTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  agent.phone,
                  style: TextStyle(color: SwaTheme.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ],
          if (agent?.specializations != null &&
              agent!.specializations.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: agent.specializations
                  .map(
                    (s) => Chip(
                      label: Text(s, style: const TextStyle(fontSize: 11)),
                      backgroundColor: SwaTheme.primary.withOpacity(0.08),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatChip(
                Icons.home_work_outlined,
                '${agent?.totalProperties ?? 0}',
                'biens',
              ),
              const SizedBox(width: 12),
              if (agent?.isVerified == true)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: SwaTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, size: 14, color: SwaTheme.success),
                      const SizedBox(width: 4),
                      Text(
                        'Vérifié',
                        style: TextStyle(
                          fontSize: 12,
                          color: SwaTheme.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: SwaTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: SwaTheme.primary),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedProperty(BuildContext context, WidgetRef ref) {
    final propertyAsync = ref.watch(swaPropertyProvider(highlightPropertyId!));
    return propertyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
      data: (property) {
        if (property == null) return const SizedBox.shrink();
        return Container(
          decoration: BoxDecoration(
            color: SwaTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: SwaTheme.primary.withOpacity(0.3),
              width: 2,
            ),
            boxShadow: SwaTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (property.images.isNotEmpty)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  child: Image.network(
                    SwaAppConfig.mediaUrl(property.images.first),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180,
                      color: SwaTheme.surfaceVariant,
                      child: Icon(
                        Icons.home_rounded,
                        size: 60,
                        color: SwaTheme.textTertiary,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.formattedPrice,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: SwaTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.bed_outlined,
                          size: 14,
                          color: SwaTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${property.bedrooms}',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.square_foot,
                          size: 14,
                          color: SwaTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${property.area.toInt()}m²',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.go('/property/${property.id}'),
                            icon: const Icon(Icons.info_outline, size: 16),
                            label: const Text('Détails'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SwaTheme.primary,
                              side: const BorderSide(color: SwaTheme.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VisiteEnLigneButton(
                            propertyId: property.id,
                            agentId: property.agentId,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPropertiesList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Property>> propertiesAsync,
  ) {
    return propertiesAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Center(
        child: Text(
          'Erreur: $e',
          style: TextStyle(color: SwaTheme.textSecondary),
        ),
      ),
      data: (properties) {
        final filtered = highlightPropertyId != null
            ? properties.where((p) => p.id != highlightPropertyId).toList()
            : properties;
        if (filtered.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.home_work_outlined,
                    size: 48,
                    color: SwaTheme.textTertiary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aucun autre bien disponible',
                    style: TextStyle(color: SwaTheme.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _buildPropertyTile(context, filtered[index]),
        );
      },
    );
  }

  Widget _buildPropertyTile(BuildContext context, Property property) {
    return GestureDetector(
      onTap: () => context.go('/property/${property.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
              child: property.images.isNotEmpty
                  ? Image.network(
                      SwaAppConfig.mediaUrl(property.images.first),
                      width: 100,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 100,
                        height: 90,
                        color: SwaTheme.surfaceVariant,
                        child: Icon(
                          Icons.home_outlined,
                          color: SwaTheme.textTertiary,
                        ),
                      ),
                    )
                  : Container(
                      width: 100,
                      height: 90,
                      color: SwaTheme.surfaceVariant,
                      child: Icon(
                        Icons.home_outlined,
                        color: SwaTheme.textTertiary,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SwaTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.formattedPrice,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: SwaTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 11,
                          color: SwaTheme.textTertiary,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            property.location.city.isNotEmpty
                                ? property.location.city
                                : property.location.address,
                            style: TextStyle(
                              fontSize: 11,
                              color: SwaTheme.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: SwaTheme.textTertiary),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _VisiteEnLigneButton extends ConsumerWidget {
  final String propertyId;
  final String? agentId;

  const _VisiteEnLigneButton({required this.propertyId, this.agentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (agentId == null) {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.videocam_off, size: 16),
        label: const Text('Visite en ligne'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.grey[600],
        ),
      );
    }

    // Vérifier la permission live (le backend gère déjà la logique officiel vs owner)
    final livePermissionAsync = ref.watch(livePermissionProvider(propertyId));

    return livePermissionAsync.when(
      loading: () => ElevatedButton.icon(
        onPressed: null,
        icon: const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
        label: const Text('Visite en ligne'),
        style: ElevatedButton.styleFrom(
          backgroundColor: SwaTheme.primary,
          foregroundColor: Colors.white,
        ),
      ),
      error: (_, __) => ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.videocam_off, size: 16),
        label: const Text('Visite en ligne'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.grey[600],
        ),
      ),
      data: (livePerm) {
        if (!livePerm.hasPermission) {
          return Tooltip(
            message: 'Permission live requise — contactez votre superviseur',
            child: ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Vous n\'avez pas la permission de faire des visites live.',
                  ),
                ),
              ),
              icon: const Icon(Icons.videocam_off, size: 16),
              label: const Text('Visite en ligne'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.grey[600],
              ),
            ),
          );
        }

        return ElevatedButton.icon(
          onPressed: () => showVisiteEnLigneSheet(
            context,
            propertyId: propertyId,
            agentId: agentId,
          ),
          icon: const Icon(Icons.videocam_outlined, size: 16),
          label: const Text('Visite en ligne'),
          style: ElevatedButton.styleFrom(
            backgroundColor: SwaTheme.primary,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }
}
