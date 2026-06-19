// Visite en ligne : 1 000 FCFA facturés après la visite, le client accepte volontairement
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/providers/swa_providers.dart';
import '../../../../core/providers/auth_provider.dart';

void showVisiteEnLigneSheet(
  BuildContext context, {
  String? propertyId,
  String? agentId,
  String? conversationId,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => VisiteEnLigneSheet(
      propertyId: propertyId,
      agentId: agentId,
      conversationId: conversationId,
    ),
  );
}

class VisiteEnLigneSheet extends ConsumerStatefulWidget {
  final String? propertyId;
  final String? agentId;
  final String? conversationId;

  const VisiteEnLigneSheet({super.key, this.propertyId, this.agentId, this.conversationId});

  @override
  ConsumerState<VisiteEnLigneSheet> createState() => _VisiteEnLigneSheetState();
}

class _VisiteEnLigneSheetState extends ConsumerState<VisiteEnLigneSheet> {
  bool _isLoading = false;

  Future<void> _confirmerVisite() async {
    final propertyId = widget.propertyId;
    final agentId = widget.agentId;
    debugPrint('[VisiteSheet] propertyId=$propertyId agentId=$agentId conversationId=${widget.conversationId}');
    if (propertyId == null || agentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Informations manquantes — propertyId: $propertyId, agentId: $agentId'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final dio = ref.read(dioProvider);

    try {
      final body = <String, dynamic>{
        'property_id': propertyId,
        'agent_id': agentId,
        'notes': 'Visite en ligne demandée via l\'application SWA.',
      };
      if (widget.conversationId != null) body['conversation_id'] = widget.conversationId;

      await dio.post('/swa/visits/request', data: body);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande envoyée. L\'agent doit accepter avant la visite. 1 000 FCFA seront facturés après.'),
            backgroundColor: SwaTheme.primary,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        final msg = e.response?.statusCode == 401
            ? 'Connectez-vous pour demander une visite.'
            : 'Erreur : ${e.response?.data?['detail'] ?? e.message}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Icon(Icons.videocam_rounded, size: 56, color: SwaTheme.primary),
            const SizedBox(height: 16),
            Text(
              'Visite en ligne',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: SwaTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Effectuez une visite à distance avec l\'agent via IDJOWLE. Après la visite, 1 000 FCFA seront facturés. Vous acceptez volontairement ce tarif.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: SwaTheme.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 14, color: SwaTheme.textTertiary),
                const SizedBox(width: 4),
                Text(
                  'Visite planifiée dans 1 heure par défaut',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SwaTheme.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: SwaTheme.primary),
                      foregroundColor: SwaTheme.primary,
                    ),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _confirmerVisite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SwaTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Confirmer la demande'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
