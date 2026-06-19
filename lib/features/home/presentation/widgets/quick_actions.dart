import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/horizontal_scrollable_section.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      {
        'title': 'Recherche',
        'icon': Icons.search,
        'color': Colors.blue,
        'onTap': () => context.go('/search'),
      },
      {
        'title': 'Favoris',
        'icon': Icons.favorite,
        'color': Colors.red,
        'onTap': () => context.go('/favorites'),
      },
      {
        'title': 'Visites',
        'icon': Icons.visibility,
        'color': Colors.green,
        'onTap': () => context.go('/visits'),
      },
      {
        'title': 'Alertes',
        'icon': Icons.notifications,
        'color': Colors.orange,
        'onTap': () => context.go('/alerts'),
      },
      {
        'title': 'Estimation',
        'icon': Icons.assessment,
        'color': Colors.purple,
        'onTap': () => context.go('/estimation'),
      },
      {
        'title': 'Contact',
        'icon': Icons.contact_support,
        'color': Colors.teal,
        'onTap': () => context.go('/contact'),
      },
    ];

    return HorizontalScrollableSection(
      title: '',
      itemWidth: 90,
      itemHeight: 80,
      children: actions.map((action) {
        return CompactActionCard(
          title: action['title'] as String,
          icon: action['icon'] as IconData,
          color: action['color'] as Color,
          onTap: action['onTap'] as VoidCallback,
        );
      }).toList(),
    );
  }
}