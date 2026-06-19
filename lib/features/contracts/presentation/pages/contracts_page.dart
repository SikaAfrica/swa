import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../../core/widgets/swa_app_bar.dart';

class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Gestion des contrats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: SwaTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fonctionnalité en développement',
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
