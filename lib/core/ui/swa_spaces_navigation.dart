// Navigation des espaces SIKA pour SWA
import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';

class SwaSpacesNavigation extends StatelessWidget {
  final String currentSpace;
  final Function(String) onSpaceSelected;
  
  const SwaSpacesNavigation({
    super.key,
    required this.currentSpace,
    required this.onSpaceSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        border: Border(
          bottom: BorderSide(
            color: SwaTheme.border,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: _spaces.length,
        itemBuilder: (context, index) {
          final space = _spaces[index];
          final isSelected = space['key'] == currentSpace;
          
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _SpaceButton(
              space: space,
              isSelected: isSelected,
              onTap: () => onSpaceSelected(space['key']),
            ),
          );
        },
      ),
    );
  }

  // Espaces SIKA disponibles
  static const List<Map<String, dynamic>> _spaces = [
    {
      'key': 'idjowle',
      'name': 'Idjowlê',
      'icon': Icons.chat_bubble_outline,
      'color': Color(0xFF00b7ff),
      'description': 'Messagerie et communication',
    },
    {
      'key': 'djassi',
      'name': 'Djassi',
      'icon': Icons.newspaper,
      'color': Color(0xFFe74c3c),
      'description': 'Actualités et journalisme',
    },
    {
      'key': 'djuman',
      'name': 'Djuman',
      'icon': Icons.business_center,
      'color': Color(0xFF8e44ad),
      'description': 'Gestion d\'entreprise',
    },
    {
      'key': 'loto',
      'name': 'Loto',
      'icon': Icons.local_shipping,
      'color': Color(0xFF1e3a8a),
      'description': 'Transport et logistique',
    },
    {
      'key': 'atta',
      'name': 'Atta',
      'icon': Icons.storefront,
      'color': Color(0xFFf59e0b),
      'description': 'E-commerce et marketplace',
    },
    {
      'key': 'diwle',
      'name': 'Diwlê',
      'icon': Icons.restaurant,
      'color': Color(0xFF049999),
      'description': 'Restauration et gastronomie',
    },
    {
      'key': 'swa',
      'name': 'Swa',
      'icon': Icons.business,
      'color': Color(0xFF6B7280),
      'description': 'Immobilier et propriétés',
    },
    {
      'key': 'moto',
      'name': 'Moto',
      'icon': Icons.motorcycle,
      'color': Color(0xFF1E40AF),
      'description': 'Livraison express',
    },
    {
      'key': 'fie',
      'name': 'Fié',
      'icon': Icons.eco,
      'color': Color(0xFF42b167),
      'description': 'Agriculture et élevage',
    },
    {
      'key': 'emoney',
      'name': 'Sîka',
      'icon': Icons.account_balance_wallet,
      'color': Color(0xFFbf8c36),
      'description': 'E-money et paiements',
    },
  ];
}

class _SpaceButton extends StatelessWidget {
  final Map<String, dynamic> space;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _SpaceButton({
    required this.space,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = space['color'] as Color;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 60,
        height: 56,
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : SwaTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected 
                    ? color.withOpacity(0.2) 
                    : color.withOpacity(0.1),
              ),
              child: Icon(
                space['icon'] as IconData,
                color: isSelected ? color : color.withOpacity(0.7),
                size: 18,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              space['name'] as String,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? color : SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
