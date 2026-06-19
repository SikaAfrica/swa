import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../data/models/swa_delivery_model.dart';

/// Widget pour afficher une carte de livraison
class DeliveryCard extends StatelessWidget {
  final SwaDelivery delivery;
  final VoidCallback onTap;
  final VoidCallback? onTrack;
  final VoidCallback? onCancel;

  const DeliveryCard({
    super.key,
    required this.delivery,
    required this.onTap,
    this.onTrack,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec statut et type
              Row(
                children: [
                  // Icône de statut
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getStatusColor().withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      _getStatusIcon(),
                      color: _getStatusColor(),
                      size: 20,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Informations principales
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          delivery.propertyTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: SwaTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${delivery.displayDeliveryType} • ${delivery.displayPriority}',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Badge de statut
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      delivery.displayStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Adresses
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: SwaTheme.textSecondaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Retrait',
                              style: TextStyle(
                                fontSize: 12,
                                color: SwaTheme.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          delivery.pickupAddress,
                          style: TextStyle(
                            fontSize: 13,
                            color: SwaTheme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: SwaTheme.textSecondaryColor,
                  ),
                  
                  const SizedBox(width: 8),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: SwaTheme.textSecondaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Livraison',
                              style: TextStyle(
                                fontSize: 12,
                                color: SwaTheme.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          delivery.deliveryAddress,
                          style: TextStyle(
                            fontSize: 13,
                            color: SwaTheme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Informations complémentaires
              Row(
                children: [
                  // Coût
                  Icon(
                    Icons.attach_money,
                    size: 16,
                    color: SwaTheme.textSecondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    delivery.displayCost,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Agent
                  Icon(
                    Icons.person_outline,
                    size: 16,
                    color: SwaTheme.textSecondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    delivery.agentName,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textColor,
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Heure
                  Text(
                    delivery.displayTime,
                    style: TextStyle(
                      fontSize: 11,
                      color: SwaTheme.textSecondaryColor,
                    ),
                  ),
                ],
              ),
              
              // Actions
              if (onTrack != null || onCancel != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (onTrack != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onTrack,
                          icon: const Icon(Icons.gps_fixed, size: 16),
                          label: const Text('Suivre'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SwaTheme.primaryColor,
                            side: const BorderSide(color: SwaTheme.primaryColor),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    
                    if (onTrack != null && onCancel != null)
                      const SizedBox(width: 8),
                    
                    if (onCancel != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.cancel_outlined, size: 16),
                          label: const Text('Annuler'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SwaTheme.errorColor,
                            side: const BorderSide(color: SwaTheme.errorColor),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (delivery.status) {
      case 'pending':
        return Icons.schedule;
      case 'confirmed':
        return Icons.check_circle;
      case 'picked_up':
        return Icons.local_shipping;
      case 'in_transit':
        return Icons.directions_bike;
      case 'delivered':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor() {
    switch (delivery.status) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'confirmed':
        return const Color(0xFF42A5F5); // Bleu
      case 'picked_up':
        return const Color(0xFF7E57C2); // Violet
      case 'in_transit':
        return const Color(0xFF26A69A); // Teal
      case 'delivered':
        return const Color(0xFF66BB6A); // Vert
      case 'cancelled':
        return const Color(0xFFEF5350); // Rouge
      case 'failed':
        return const Color(0xFFEF5350); // Rouge
      default:
        return const Color(0xFF9E9E9E); // Gris
    }
  }
}
