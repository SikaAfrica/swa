import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../../../core/config/swa_environment.dart';
import '../../../../core/theme/swa_theme.dart';

class SpacesPage extends ConsumerWidget {
  const SpacesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentsAsync = ref.watch(swaAgentsListProvider);

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Espaces'),
        backgroundColor: SwaTheme.surface,
        foregroundColor: SwaTheme.textPrimary,
        elevation: 0,
      ),
      body: agentsAsync.when(
        data: (agents) {
          if (agents.isEmpty) {
            return Center(
              child: Text(
                'Aucun espace pour le moment',
                style: TextStyle(color: SwaTheme.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: agents.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final agent = agents[index];
              return InkWell(
                onTap: () => context.go('/space/${agent.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SwaTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: SwaTheme.cardShadow,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: SwaTheme.primary.withOpacity(0.12),
                        backgroundImage: (agent.avatar != null && agent.avatar!.isNotEmpty)
                            ? NetworkImage(SwaAppConfig.mediaUrl(agent.avatar!))
                            : null,
                        child: (agent.avatar == null || agent.avatar!.isEmpty)
                            ? Icon(Icons.business, color: SwaTheme.primary)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              agent.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: SwaTheme.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              agent.phone,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: SwaTheme.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: SwaTheme.textTertiary),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Erreur de chargement',
                  style: TextStyle(color: SwaTheme.textPrimary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  style: TextStyle(color: SwaTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(swaAgentsListProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
