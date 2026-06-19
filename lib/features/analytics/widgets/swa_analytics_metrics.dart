// Widget métriques d'analytics SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';

class SwaAnalyticsMetrics extends StatelessWidget {
  final SwaAnalytics analytics;

  const SwaAnalyticsMetrics({
    super.key,
    required this.analytics,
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
          Text(
            'Métriques Clés',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SwaMetricCard(
                  title: 'Propriétés',
                  value: analytics.totalProperties.toString(),
                  icon: Icons.home_outlined,
                  color: SwaTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SwaMetricCard(
                  title: 'Vues',
                  value: analytics.totalViews.toString(),
                  icon: Icons.visibility_outlined,
                  color: SwaTheme.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SwaMetricCard(
                  title: 'Demandes',
                  value: analytics.totalInquiries.toString(),
                  icon: Icons.message_outlined,
                  color: SwaTheme.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SwaMetricCard(
                  title: 'Conversion',
                  value: '${analytics.conversionRate.toStringAsFixed(1)}%',
                  icon: Icons.trending_up_outlined,
                  color: SwaTheme.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SwaMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const SwaMetricCard({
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
          color: SwaTheme.surfaceVariant,
          borderRadius: SwaTheme.borderRadius,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: SwaTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
