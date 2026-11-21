import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_bottom_sheet.dart';

/// Guard pour protéger les actions sensibles
/// Vérifie l'authentification avant d'exécuter une action
class AuthGuard {
  /// Vérifie si l'utilisateur est authentifié
  /// Si non, ouvre le modal de connexion
  /// Retourne true si authentifié, false sinon
  static Future<bool> requireAuth(
    BuildContext context,
    WidgetRef ref, {
    String? redirectTo,
  }) async {
    final authState = ref.read(authStateProvider);
    
    if (authState.isAuthenticated) {
      return true;
    }
    
    // Non authentifié -> ouvrir le modal de connexion
    await AuthBottomSheet.show(
      context,
      redirectTo: redirectTo,
    );
    
    // Vérifier à nouveau après la tentative de connexion
    final newState = ref.read(authStateProvider);
    return newState.isAuthenticated;
  }

  /// Exécute une action seulement si authentifié
  /// Sinon, ouvre le modal de connexion
  static Future<T?> executeIfAuthenticated<T>({
    required BuildContext context,
    required WidgetRef ref,
    required Future<T> Function() action,
    String? redirectTo,
  }) async {
    final isAuthenticated = await requireAuth(
      context,
      ref,
      redirectTo: redirectTo,
    );
    
    if (isAuthenticated) {
      return await action();
    }
    
    return null;
  }

  /// Version synchrone pour les actions simples
  /// Retourne true si authentifié, false sinon
  static bool checkAuth(BuildContext context, WidgetRef ref) {
    final authState = ref.read(authStateProvider);
    
    if (authState.isAuthenticated) {
      return true;
    }
    
    // Non authentifié -> ouvrir le modal de connexion
    AuthBottomSheet.show(context);
    return false;
  }
}

/// Widget wrapper pour protéger les routes/actions
class AuthRequired extends ConsumerWidget {
  final Widget child;
  final String? redirectTo;

  const AuthRequired({
    super.key,
    required this.child,
    this.redirectTo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    if (authState.isAuthenticated) {
      return child;
    }
    
    // Afficher un placeholder ou rediriger
    return _AuthPlaceholder(onTap: () {
      AuthBottomSheet.show(context, redirectTo: redirectTo);
    });
  }
}

class _AuthPlaceholder extends StatelessWidget {
  final VoidCallback onTap;

  const _AuthPlaceholder({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'Connexion requise',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Connectez-vous pour accéder à cette fonctionnalité',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: Icon(Icons.login),
            label: Text('Se connecter'),
          ),
        ],
      ),
    );
  }
}
