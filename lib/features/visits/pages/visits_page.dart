// Page de gestion des visites SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/providers/swa_providers.dart';
import '../widgets/visit_card_widget.dart';

class VisitsPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  const VisitsPage({super.key, this.initialQuery});

  @override
  ConsumerState<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends ConsumerState<VisitsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStatus = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.initialQuery != null) {
      _searchQuery = widget.initialQuery!;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Visit> _filter(List<Visit> visits, String liveQuery) {
    var list = _selectedStatus == 'all'
        ? visits
        : visits.where((v) => v.status == _selectedStatus).toList();
    final q = liveQuery.trim().isNotEmpty
        ? liveQuery.trim().toLowerCase()
        : _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((v) {
        return (v.propertyId.toLowerCase().contains(q)) ||
               (v.notes?.toLowerCase().contains(q) ?? false) ||
               (v.status.toLowerCase().contains(q));
      }).toList();
    }
    return list;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: AppBar(
        title: const Text('Visites'),
        backgroundColor: SwaTheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(swaVisitsNotifierProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: SwaTheme.primary,
          unselectedLabelColor: SwaTheme.textSecondary,
          indicatorColor: SwaTheme.primary,
          onTap: (index) {
            final statuses = ['all', 'scheduled', 'confirmed', 'completed'];
            setState(() {
              _selectedStatus = statuses[index];
            });
          },
          tabs: const [
            Tab(text: 'Toutes'),
            Tab(text: 'Planifiées'),
            Tab(text: 'Confirmées'),
            Tab(text: 'Terminées'),
          ],
        ),
      ),
      body: ref.watch(swaVisitsNotifierProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildErrorState(),
        data: (visits) {
          final liveQuery = ref.watch(swaVisitSearchQueryProvider);
          final filtered = _filter(visits, liveQuery);
          if (filtered.isEmpty) return _buildEmptyState();
          return RefreshIndicator(
            onRefresh: () => ref.read(swaVisitsNotifierProvider.notifier).refresh(),
            child: ListView.builder(
              padding: SwaTheme.paddingMedium,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final visit = filtered[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: VisitCardWidget(
                    visit: visit,
                    onStatusUpdate: (_) {},
                    onEdit: () => _showSnackBar('Édition de visite à venir'),
                    onCancel: () => _showCancelVisitDialog(visit),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: null,
    );
  }

  Widget _buildErrorState() {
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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Une erreur est survenue',
              style: TextStyle(fontSize: 14, color: SwaTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.read(swaVisitsNotifierProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _selectedStatus == 'all' ? Icons.calendar_today_outlined : Icons.event_busy,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              _selectedStatus == 'all' ? 'Aucune visite' : 'Aucune visite ${_getStatusText()}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedStatus == 'all'
                  ? 'Planifiez votre première visite'
                  : 'Aucune visite dans cette catégorie',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
          ],
        ),
      ),
    );
  }

  void _showCancelVisitDialog(Visit visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la visite'),
        content: Text(
          'Êtes-vous sûr de vouloir annuler la visite du ${_formatDate(visit.scheduledDate)} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Non'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final ok = await ref
                  .read(swaVisitsNotifierProvider.notifier)
                  .cancelVisit(visit.id);
              _showSnackBar(ok ? 'Visite annulée' : 'Erreur lors de l\'annulation');
            },
            style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.error),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
  }

  String _getStatusText() {
    switch (_selectedStatus) {
      case 'scheduled':
        return 'planifiée';
      case 'confirmed':
        return 'confirmée';
      case 'completed':
        return 'terminée';
      default:
        return '';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
