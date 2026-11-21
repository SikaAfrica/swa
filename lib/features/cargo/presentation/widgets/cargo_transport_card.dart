import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../data/models/swa_cargo_model.dart';

/// Widget pour afficher une carte de transport de marchandises
class CargoTransportCard extends StatelessWidget {
  final SwaCargoTransport transport;
  final VoidCallback onTap;
  final VoidCallback? onTrack;
  final VoidCallback? onCancel;
  final VoidCallback? onChat;
  final VoidCallback? onCall;

  const CargoTransportCard({
    super.key,
    required this.transport,
    required this.onTap,
    this.onTrack,
    this.onCancel,
    this.onChat,
    this.onCall,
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
                          transport.propertyTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: SwaTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${transport.displayCargoType} • ${transport.displayPriority}',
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
                      transport.displayStatus,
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
              
              // Description et caractéristiques
              if (transport.description.isNotEmpty) ...[
                Text(
                  transport.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: SwaTheme.textColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
              ],
              
              // Caractéristiques du cargo
              Row(
                children: [
                  // Poids
                  Icon(
                    Icons.fitness_center,
                    size: 16,
                    color: SwaTheme.textSecondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    transport.displayWeight,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Volume
                  Icon(
                    Icons.inventory_2,
                    size: 16,
                    color: SwaTheme.textSecondaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    transport.displayVolume,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Valeur estimée
                  if (transport.estimatedValue != null && transport.estimatedValue! > 0) ...[
                    Icon(
                      Icons.monetization_on,
                      size: 16,
                      color: SwaTheme.textSecondaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      transport.displayValue,
                      style: TextStyle(
                        fontSize: 13,
                        color: SwaTheme.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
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
                          transport.pickupAddress,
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
                          transport.deliveryAddress,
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
                    transport.displayCost,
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
                    transport.agentName,
                    style: TextStyle(
                      fontSize: 13,
                      color: SwaTheme.textColor,
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Heure
                  Text(
                    transport.displayTime,
                    style: TextStyle(
                      fontSize: 11,
                      color: SwaTheme.textSecondaryColor,
                    ),
                  ),
                ],
              ),
              
              // Progression (pour les transports actifs)
              if (transport.isActive) ...[
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Progression',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(transport.progressPercentage * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: transport.progressPercentage,
                      backgroundColor: SwaTheme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
                    ),
                  ],
                ),
              ],
              
              // Boutons Chat / Appeler (si chauffeur assigné)
              if (onChat != null || onCall != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (onChat != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onChat,
                          icon: const Icon(Icons.chat_bubble_outline, size: 16),
                          label: const Text('Discuter'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SwaTheme.primaryColor,
                            side: BorderSide(color: SwaTheme.primaryColor),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    if (onChat != null && onCall != null)
                      const SizedBox(width: 8),
                    if (onCall != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCall,
                          icon: const Icon(Icons.phone, size: 16),
                          label: const Text('Appeler'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF66BB6A),
                            side: const BorderSide(color: Color(0xFF66BB6A)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              // Actions Suivre / Annuler
              if (onTrack != null || onCancel != null) ...[
                const SizedBox(height: 8),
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
                            side: BorderSide(color: SwaTheme.primaryColor),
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
                            side: BorderSide(color: SwaTheme.errorColor),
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
    switch (transport.status) {
      case 'pending':
        return Icons.schedule;
      case 'confirmed':
        return Icons.check_circle;
      case 'loading':
        return Icons.inventory_2;
      case 'in_transit':
        return Icons.local_shipping;
      case 'unloading':
        return Icons.inventory;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      case 'delayed':
        return Icons.schedule;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor() {
    switch (transport.status) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'confirmed':
        return const Color(0xFF42A5F5); // Bleu
      case 'loading':
        return const Color(0xFF7E57C2); // Violet
      case 'in_transit':
        return const Color(0xFF26A69A); // Teal
      case 'unloading':
        return const Color(0xFF9C27B0); // Violet foncé
      case 'completed':
        return const Color(0xFF66BB6A); // Vert
      case 'cancelled':
        return const Color(0xFFEF5350); // Rouge
      case 'delayed':
        return const Color(0xFFFFA726); // Orange
      default:
        return const Color(0xFF9E9E9E); // Gris
    }
  }
}
