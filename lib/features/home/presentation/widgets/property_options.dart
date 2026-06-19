import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/horizontal_scrollable_section.dart';

class PropertyOptions extends StatelessWidget {
  const PropertyOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final propertyTypes = [
      {'name': 'Villa', 'icon': Icons.home, 'color': Colors.blue},
      {'name': 'Appartement', 'icon': Icons.apartment, 'color': Colors.green},
      {'name': 'Studio', 'icon': Icons.meeting_room, 'color': Colors.orange},
      {'name': 'Bureau', 'icon': Icons.business, 'color': Colors.purple},
      {'name': 'Terrain', 'icon': Icons.landscape, 'color': Colors.brown},
      {'name': 'Commerce', 'icon': Icons.store, 'color': Colors.red},
      {'name': 'Garage', 'icon': Icons.garage, 'color': Colors.grey},
      {'name': 'Chambre', 'icon': Icons.bed, 'color': Colors.pink},
    ];

    return HorizontalScrollableSection(
      title: '',
      itemWidth: 80,
      itemHeight: 70,
      children: propertyTypes.map((propertyType) {
        return CompactOptionCard(
          title: propertyType['name'] as String,
          icon: propertyType['icon'] as IconData,
          color: propertyType['color'] as Color,
          onTap: () => context.go('/properties?type=${(propertyType['name'] as String).toLowerCase()}'),
        );
      }).toList(),
    );
  }
}
