import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/presentation/pages/login_page.dart';

/// Modal de connexion glissant du bas vers le haut
/// Utilise DraggableScrollableSheet pour un effet de swipe naturel
class AuthBottomSheet extends ConsumerStatefulWidget {
  final String? redirectTo;

  const AuthBottomSheet({
    super.key,
    this.redirectTo,
  });

  static Future<void> show(BuildContext context, {String? redirectTo}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AuthBottomSheet(redirectTo: redirectTo),
    );
  }

  @override
  ConsumerState<AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends ConsumerState<AuthBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Barre de poignée pour le swipe
              Container(
                margin: EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header avec bouton fermer
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Connexion',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              // Contenu de connexion
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: _buildLoginForm(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoginForm() {
    // Réutiliser le contenu de LoginPage mais adapté pour le modal
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Connectez-vous pour accéder à toutes les fonctionnalités',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
        // Email field
        TextField(
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: 16),
        // Password field
        TextField(
          decoration: InputDecoration(
            labelText: 'Mot de passe',
            prefixIcon: Icon(Icons.lock_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            suffixIcon: Icon(Icons.visibility_outlined),
          ),
          obscureText: true,
        ),
        SizedBox(height: 8),
        // Forgot password
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              // TODO: Navigation vers mot de passe oublié
            },
            child: Text('Mot de passe oublié ?'),
          ),
        ),
        SizedBox(height: 24),
        // Login button
        ElevatedButton(
          onPressed: () => _handleLogin(),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Se connecter',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(height: 16),
        // Divider
        Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('ou', style: TextStyle(color: Colors.grey)),
            ),
            Expanded(child: Divider()),
          ],
        ),
        SizedBox(height: 16),
        // Social login buttons
        OutlinedButton.icon(
          onPressed: () => _handleSocialLogin('google'),
          icon: Icon(Icons.g_mobiledata),
          label: Text('Continuer avec Google'),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _handleSocialLogin('facebook'),
          icon: Icon(Icons.facebook),
          label: Text('Continuer avec Facebook'),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        SizedBox(height: 24),
        // Register link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Pas encore de compte ? '),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Navigation vers inscription
              },
              child: Text("S'inscrire"),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handleLogin() async {
    // TODO: Implémenter la logique de connexion via auth_provider
    // Pour l'instant, simuler une connexion réussie
    final authNotifier = ref.read(authStateProvider.notifier);
    // authNotifier.login(email, password);
    
    // Après connexion réussie, rediriger
    if (mounted) {
      Navigator.pop(context);
      if (widget.redirectTo != null) {
        context.go(widget.redirectTo!);
      }
    }
  }

  Future<void> _handleSocialLogin(String provider) async {
    // TODO: Implémenter la connexion sociale
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connexion $provider non implémentée')),
    );
  }
}
