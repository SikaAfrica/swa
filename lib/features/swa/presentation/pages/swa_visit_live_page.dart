// 📁 features/swa/presentation/pages/swa_visit_live_page.dart
// Page pour les visites immobilières live via IDJOWLÊ

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/swa_idjowle_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/services/swa_idjowle_service.dart';
import '../../../swa/data/models/property_model.dart';
import '../widgets/property_info_card.dart';
import '../widgets/visit_controls_widget.dart';
import '../widgets/idjowle_call_interface.dart';

class SwaVisitLivePage extends ConsumerStatefulWidget {
  final String propertyId;
  final String agentId;
  final String? clientId;
  final SwaPropertyInfo? property;

  const SwaVisitLivePage({
    super.key,
    required this.propertyId,
    required this.agentId,
    this.clientId,
    this.property,
  });

  @override
  ConsumerState<SwaVisitLivePage> createState() => _SwaVisitLivePageState();
}

class _SwaVisitLivePageState extends ConsumerState<SwaVisitLivePage> {
  SwaVisitSession? _currentVisit;
  bool _isLoading = false;
  bool _isStartingVisit = false;
  bool _videoEnabled = true;
  bool _audioEnabled = true;

  @override
  Widget build(BuildContext context) {
    final swaIdjowleService = ref.watch(swaIdjowleServiceProvider);
    final activeVisitsAsync = ref.watch(activeVisitsProvider);
    final propertyVisitStatusAsync = ref.watch(propertyVisitStatusProvider(widget.propertyId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Visite Live'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => _showVisitHistory(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Section propriété
          _buildPropertySection(context),
          
          // Section statut visite
          _buildVisitStatusSection(context, propertyVisitStatusAsync),
          
          // Section contrôles
          Expanded(
            child: _buildControlsSection(context, swaIdjowleService, activeVisitsAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertySection(BuildContext context) {
    final property = widget.property;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.home, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Propriété',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (property != null) ...[
            Text(
              property.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    property.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.category, size: 16),
                const SizedBox(width: 4),
                Text(
                  property.type.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  '${property.price.toStringAsFixed(0)} XOF',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              'Chargement des informations de la propriété...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVisitStatusSection(
    BuildContext context, 
    AsyncValue<bool> propertyVisitStatusAsync
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: propertyVisitStatusAsync.value == true 
          ? Colors.orange.withOpacity(0.1)
          : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: propertyVisitStatusAsync.value == true 
            ? Colors.orange
            : Colors.grey.withOpacity(0.3),
        ),
      ),
      child: propertyVisitStatusAsync.when(
        data: (hasActiveVisit) => Column(
          children: [
            Row(
              children: [
                Icon(
                  hasActiveVisit ? Icons.video_call : Icons.video_call_outlined,
                  color: hasActiveVisit ? Colors.orange : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  hasActiveVisit ? 'Visite en cours' : 'Aucune visite active',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: hasActiveVisit ? Colors.orange : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (hasActiveVisit) ...[
              const SizedBox(height: 8),
              Text(
                'Une visite est actuellement en cours pour cette propriété.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        loading: () => Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text('Vérification du statut...'),
          ],
        ),
        error: (error, stack) => Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Text('Erreur de vérification'),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsSection(
    BuildContext context,
    SwaIdjowleService swaIdjowleService,
    AsyncValue<List<SwaVisitSession>> activeVisitsAsync
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bouton principal
          if (_currentVisit == null) ...[
            ElevatedButton.icon(
              onPressed: _isStartingVisit ? null : () => _startVisit(context, swaIdjowleService),
              icon: _isStartingVisit 
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Icon(Icons.video_call),
              label: Text(_isStartingVisit ? 'Démarrage...' : '🎥 Démarrer Visite Live'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            // Session active
            VisitControlsWidget(
              visitSession: _currentVisit!,
              onEndVisit: () => _endVisit(context, swaIdjowleService),
              onToggleVideo: () => _toggleVideo(),
              onToggleAudio: () => _toggleAudio(),
            ),
            const SizedBox(height: 16),
          ],

          // Visites actives
          Text(
            'Visites actives',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: activeVisitsAsync.when(
              data: (visits) => visits.isEmpty
                ? _buildEmptyVisitsList(context)
                : _buildVisitsList(context, visits),
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorWidget(context, error.toString()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyVisitsList(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_call_outlined,
            size: 64,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune visite active',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Démarrez une nouvelle visite pour voir apparaître les sessions actives',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVisitsList(BuildContext context, List<SwaVisitSession> visits) {
    return ListView.builder(
      itemCount: visits.length,
      itemBuilder: (context, index) {
        final visit = visits[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(visit.status),
              child: Icon(
                _getStatusIcon(visit.status),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text('Visite ${visit.visitCode}'),
            subtitle: Text(
              'Démarrée à ${_formatTime(visit.startedAt)}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.video_call),
                  onPressed: () => _joinVisit(context, visit),
                ),
                IconButton(
                  icon: Icon(Icons.info_outline),
                  onPressed: () => _showVisitDetails(context, visit),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, color: Colors.red, size: 64),
          const SizedBox(height: 16),
          Text(
            'Erreur de chargement',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.refresh(activeVisitsProvider),
            child: Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Future<void> _startVisit(BuildContext context, SwaIdjowleService swaIdjowleService) async {
    setState(() => _isStartingVisit = true);

    try {
      final authState = ref.read(authStateProvider);
      final currentUserId = authState.user?.id;
      
      if (currentUserId == null) {
        throw Exception('Utilisateur non authentifié');
      }
      
      final visitSession = await swaIdjowleService.startPropertyVisit(
        propertyId: widget.propertyId,
        agentId: widget.agentId,
        clientId: widget.clientId ?? currentUserId,
      );

      setState(() {
        _currentVisit = visitSession;
        _isStartingVisit = false;
      });

      // Naviguer vers l'interface IDJOWLÊ
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => _buildIdjowleCallInterface(visitSession),
          ),
        );
      }

    } catch (e) {
      setState(() => _isStartingVisit = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du démarrage: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _endVisit(BuildContext context, SwaIdjowleService swaIdjowleService) async {
    if (_currentVisit == null) return;

    try {
      final authState = ref.read(authStateProvider);
      final currentUserId = authState.user?.id;
      
      if (currentUserId == null) {
        throw Exception('Utilisateur non authentifié');
      }
      
      await swaIdjowleService.endPropertyVisit(
        callId: _currentVisit!.callId,
        userId: currentUserId,
      );

      setState(() => _currentVisit = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Visite terminée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la terminaison: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleVideo() async {
    if (_currentVisit == null) return;

    final authState = ref.read(authStateProvider);
    final currentUserId = authState.user?.id;
    
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non authentifié'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      final swaIdjowleService = ref.read(swaIdjowleServiceProvider);
      setState(() => _videoEnabled = !_videoEnabled);
      await swaIdjowleService.toggleVideo(_currentVisit!.callId, currentUserId, _videoEnabled);
    } catch (e) {
      setState(() => _videoEnabled = !_videoEnabled);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur toggle vidéo: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _toggleAudio() async {
    if (_currentVisit == null) return;

    final authState = ref.read(authStateProvider);
    final currentUserId = authState.user?.id;
    
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non authentifié'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      final swaIdjowleService = ref.read(swaIdjowleServiceProvider);
      setState(() => _audioEnabled = !_audioEnabled);
      await swaIdjowleService.toggleAudio(_currentVisit!.callId, currentUserId, _audioEnabled);
    } catch (e) {
      setState(() => _audioEnabled = !_audioEnabled);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur toggle audio: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _joinVisit(BuildContext context, SwaVisitSession visit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _buildIdjowleCallInterface(visit),
      ),
    );
  }

  void _showVisitDetails(BuildContext context, SwaVisitSession visit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Détails de la visite'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Code: ${visit.visitCode}'),
            Text('Statut: ${visit.status.name}'),
            Text('Démarrée: ${_formatDateTime(visit.startedAt)}'),
            if (visit.endedAt != null)
              Text('Terminée: ${_formatDateTime(visit.endedAt!)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showVisitHistory(BuildContext context) async {
    final authState = ref.read(authStateProvider);
    final currentUserId = authState.user?.id;
    
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non authentifié'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      final swaIdjowleService = ref.read(swaIdjowleServiceProvider);
      final history = await swaIdjowleService.getVisitHistory(currentUserId);
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Historique des visites'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: history.isEmpty
                ? const Center(child: Text('Aucune visite dans l\'historique'))
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final visit = history[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(visit.status),
                          child: Icon(
                            _getStatusIcon(visit.status),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text('Visite ${visit.visitCode}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Démarrée: ${_formatDateTime(visit.startedAt)}'),
                            if (visit.endedAt != null)
                              Text('Terminée: ${_formatDateTime(visit.endedAt!)}'),
                            if (visit.property != null)
                              Text(visit.property!.title),
                          ],
                        ),
                        trailing: Text(visit.status.name),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur chargement historique: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildIdjowleCallInterface(SwaVisitSession visit) {
    return IdjowleCallInterface(
      visitSession: visit,
      property: widget.property,
      onEndCall: () {
        Navigator.pop(context);
        setState(() => _currentVisit = null);
      },
    );
  }

  Color _getStatusColor(SwaVisitStatus status) {
    switch (status) {
      case SwaVisitStatus.active:
        return Colors.green;
      case SwaVisitStatus.initiating:
        return Colors.orange;
      case SwaVisitStatus.completed:
        return Colors.blue;
      case SwaVisitStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(SwaVisitStatus status) {
    switch (status) {
      case SwaVisitStatus.active:
        return Icons.video_call;
      case SwaVisitStatus.initiating:
        return Icons.hourglass_empty;
      case SwaVisitStatus.completed:
        return Icons.check;
      case SwaVisitStatus.cancelled:
        return Icons.close;
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${_formatTime(dateTime)}';
  }
}
