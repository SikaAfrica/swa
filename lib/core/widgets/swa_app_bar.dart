import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';

/// AppBar SWA réutilisable — logo centré uniquement, aucune icône
class SwaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double logoHeight;

  const SwaAppBar({
    super.key,
    this.logoHeight = 40,
    // Paramètres ignorés conservés pour compatibilité avec les appels existants
    @Deprecated('ignored') List<Widget>? actions,
    @Deprecated('ignored') bool centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Image.asset(
        'assets/images/logo.png',
        height: logoHeight,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text('SWA', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      centerTitle: true,
      backgroundColor: SwaTheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: SwaTheme.border),
      ),
      actions: const [],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
