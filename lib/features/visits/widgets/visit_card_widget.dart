// Widget carte de visite SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';

class VisitCardWidget extends StatelessWidget {
  final Visit visit;
  final Function(String)? onStatusUpdate;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;
  
  const VisitCardWidget({
    super.key,
    required this.visit,
    this.onStatusUpdate,
    this.onEdit,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: SwaTheme.paddingMedium,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildPropertyInfo(),
          const SizedBox(height: 12),
          _buildDateTime(),
          if (visit.keysDeliveryStatusLabel != null) ...[
            const SizedBox(height: 8),
            _buildKeysDelivery(),
          ],
          if (visit.notes != null) ...[
            const SizedBox(height: 12),
            _buildNotes(),
          ],
          const SizedBox(height: 16),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            visit.statusLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(),
            ),
          ),
        ),
        const Spacer(),
        Text(
          'ID: ${visit.id}',
          style: TextStyle(
            fontSize: 11,
            color: SwaTheme.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyInfo() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: SwaTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.home_outlined,
            color: SwaTheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Propriété',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SwaTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                visit.propertyId,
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
    );
  }

  Widget _buildDateTime() {
    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: SwaTheme.textSecondary,
        ),
        const SizedBox(width: 8),
        Text(
          _formatDateTime(visit.scheduledDate),
          style: TextStyle(
            fontSize: 14,
            color: SwaTheme.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          visit.statusLabel,
          style: TextStyle(
            fontSize: 12,
            color: SwaTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildKeysDelivery() {
    return Row(
      children: [
        Icon(
          Icons.vpn_key_outlined,
          size: 16,
          color: SwaTheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          'Remise des clés : ${visit.keysDeliveryStatusLabel}',
          style: TextStyle(
            fontSize: 13,
            color: SwaTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildNotes() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notes',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            visit.notes!,
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        if (visit.status == 'scheduled') ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Modifier'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SwaTheme.primary,
                side: BorderSide(color: SwaTheme.primary),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.cancel, size: 16),
              label: const Text('Annuler'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SwaTheme.error,
                side: BorderSide(color: SwaTheme.error),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ] else if (visit.status == 'cancelled') ...[
          Expanded(
            child: Text(
              'Visite annulée',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  Color _getStatusColor() {
    switch (visit.status) {
      case 'scheduled':
        return SwaTheme.info;
      case 'confirmed':
        return SwaTheme.primary;
      case 'completed':
        return SwaTheme.success;
      case 'cancelled':
        return SwaTheme.error;
      case 'rescheduled':
        return SwaTheme.warning;
      default:
        return SwaTheme.textSecondary;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final visitDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    String dateStr;
    if (visitDate == today) {
      dateStr = 'Aujourd\'hui';
    } else if (visitDate == today.add(const Duration(days: 1))) {
      dateStr = 'Demain';
    } else {
      dateStr = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
    
    final timeStr = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    
    return '$dateStr à $timeStr';
  }
}