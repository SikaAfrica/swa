import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PropertyTypes extends StatelessWidget {
  const PropertyTypes({super.key});

  @override
  Widget build(BuildContext context) {
    final propertyTypes = [
      {'name': 'Appartement', 'icon': Icons.apartment, 'color': Colors.blue},
      {'name': 'Villa', 'icon': Icons.villa, 'color': Colors.green},
      {'name': 'Studio', 'icon': Icons.home_work, 'color': Colors.orange},
      {'name': 'Maison', 'icon': Icons.home, 'color': Colors.brown},
      {'name': 'Bureau', 'icon': Icons.business, 'color': Colors.purple},
      {'name': 'Terrain', 'icon': Icons.landscape, 'color': Colors.teal},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: propertyTypes.length,
      itemBuilder: (context, index) {
        final propertyType = propertyTypes[index];
        return _buildPropertyTypeCard(
          context,
          propertyType['name'] as String,
          propertyType['icon'] as IconData,
          propertyType['color'] as Color,
        );
      },
    );
  }

  Widget _buildPropertyTypeCard(
    BuildContext context,
    String name,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () => context.go('/properties?type=${name.toLowerCase()}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.1),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
