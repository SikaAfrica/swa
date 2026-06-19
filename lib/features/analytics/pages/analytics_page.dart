// Page des analytics SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/models/swa_models.dart';
import '../../../core/services/swa_analytics_service.dart';
import '../widgets/swa_analytics_chart.dart';
import '../widgets/swa_analytics_metrics.dart';
import '../../../core/widgets/swa_app_bar.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  final SwaAnalyticsService _analyticsService = SwaAnalyticsService();
  
  SwaAnalytics? _analytics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);

    try {
      final analytics = await _analyticsService.getAnalytics();
      setState(() {
        _analytics = analytics;
      });
    } catch (e) {
      print('Error loading analytics: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _analytics == null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _loadAnalytics,
                  child: SingleChildScrollView(
                    padding: SwaTheme.paddingMedium,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildOverviewSection(),
                        const SizedBox(height: 24),
                        _buildMetricsSection(),
                        const SizedBox(height: 24),
                        _buildChartsSection(),
                        const SizedBox(height: 24),
                        _buildTopPropertiesSection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildOverviewSection() {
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
            'Aperçu Général',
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
                child: SwaAnalyticsMetric(
                  title: 'Propriétés',
                  value: _analytics!.totalProperties.toString(),
                  icon: Icons.home_outlined,
                  color: SwaTheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SwaAnalyticsMetric(
                  title: 'Vues',
                  value: _analytics!.totalViews.toString(),
                  icon: Icons.visibility_outlined,
                  color: SwaTheme.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SwaAnalyticsMetric(
                  title: 'Demandes',
                  value: _analytics!.totalInquiries.toString(),
                  icon: Icons.message_outlined,
                  color: SwaTheme.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SwaAnalyticsMetric(
                  title: 'Taux de Conversion',
                  value: '${_analytics!.conversionRate.toStringAsFixed(1)}%',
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

  Widget _buildMetricsSection() {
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
            'Métriques Détaillées',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SwaDetailedAnalyticsCard(
            title: 'Performance',
            value: '${_analytics!.conversionRate.toStringAsFixed(1)}%',
            subtitle: 'Taux de conversion moyen',
            icon: Icons.analytics_outlined,
            color: SwaTheme.primary,
            items: [
              const SwaStatItem(
                label: 'Vues totales',
                value: '0',
              ),
              const SwaStatItem(
                label: 'Demandes totales',
                value: '0',
              ),
              const SwaStatItem(
                label: 'Propriétés actives',
                value: '0',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection() {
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
            'Évolution Mensuelle',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SwaAnalyticsChart(
            title: 'Activité Mensuelle',
            data: _analytics!.monthlyStats.map((stat) => SwaChartData(
              label: stat.month,
              value: stat.views.toDouble(),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPropertiesSection() {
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
            'Propriétés Populaires',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ..._analytics!.topProperties.map((property) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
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
                        property.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: SwaTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${property.views} vues',
                        style: TextStyle(
                          fontSize: 12,
                          color: SwaTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.visibility_outlined,
                  color: SwaTheme.textTertiary,
                  size: 16,
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: SwaTheme.paddingLarge,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Impossible de charger les analytics',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadAnalytics,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
