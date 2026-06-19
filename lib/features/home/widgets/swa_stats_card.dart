// Widget carte de statistiques SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';

class SwaStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const SwaStatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: SwaTheme.paddingMedium,
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: SwaTheme.textTertiary,
                    size: 16,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget de métriques détaillées
class SwaDetailedStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final List<SwaStatItem>? items;
  final VoidCallback? onTap;

  const SwaDetailedStatsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.items,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: SwaTheme.paddingMedium,
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textPrimary,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            color: SwaTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: SwaTheme.textTertiary,
                    size: 16,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            if (items != null && items!.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...items!.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14,
                        color: SwaTheme.textSecondary,
                      ),
                    ),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SwaTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// Widget d'élément de statistique
class SwaStatItem {
  final String label;
  final String value;

  const SwaStatItem({
    required this.label,
    required this.value,
  });
}

// Widget de graphique simple
class SwaSimpleChart extends StatelessWidget {
  final String title;
  final List<SwaChartData> data;
  final Color primaryColor;
  final Color secondaryColor;

  const SwaSimpleChart({
    super.key,
    required this.title,
    required this.data,
    this.primaryColor = SwaTheme.primary,
    this.secondaryColor = SwaTheme.surfaceVariant,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        padding: SwaTheme.paddingMedium,
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: SwaTheme.borderRadius,
          boxShadow: SwaTheme.cardShadow,
        ),
        child: Center(
          child: Text(
            'Aucune donnée disponible',
            style: TextStyle(
              color: SwaTheme.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    final maxValue = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);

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
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((item) {
                final height = (item.value / maxValue) * 100;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 30,
                      height: height,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        color: SwaTheme.textSecondary,
                      ),
                    ),
                    Text(
                      item.value.toString(),
                      style: TextStyle(
                        fontSize: 10,
                        color: SwaTheme.textTertiary,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget de données de graphique
class SwaChartData {
  final String label;
  final double value;

  const SwaChartData({
    required this.label,
    required this.value,
  });
}
