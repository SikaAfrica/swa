import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';

/// AppBar SWA réutilisable avec logo
/// Utilisation: SwaAppBar() ou SwaAppBar.actions([...])
class SwaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final bool centerTitle;
  final double logoHeight;

  const SwaAppBar({
    super.key,
    this.actions,
    this.centerTitle = true,
    this.logoHeight = 64,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Image.asset(
        'assets/images/logo.png',
        height: logoHeight,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text('SWA'),
      ),
      centerTitle: centerTitle,
      backgroundColor: SwaTheme.surface,
      elevation: 0,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
