import 'package:flutter/material.dart';
import '../../../../core/theme/swa_theme.dart';
import '../pages/login_page.dart';

class AuthRequiredBottomSheet extends StatelessWidget {
  const AuthRequiredBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AuthRequiredBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle de fermeture
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Logo SWA
              Image.asset(
                'assets/images/logo.png',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
              
              const SizedBox(height: 12),
              
              // Titre compact
              Text(
                'SWA: Immobilier & Propriétés',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: SwaTheme.textSecondary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Icône cadenas
              Icon(
                Icons.lock_outline,
                size: 48,
                color: SwaTheme.textSecondary,
              ),
              
              const SizedBox(height: 16),
              
              // Titre
              Text(
                'Authentification requise',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Description
              Text(
                'Vous pouvez consulter les annonces publiquement.\nPour accéder aux Favoris, Visites, Profil et Notifications, vous devez être connecté.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: SwaTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Bouton Se connecter
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(); // Fermer le bottom sheet
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => LoginPage()),
                    );
                  },
                  icon: const Icon(Icons.login, size: 20),
                  label: const Text(
                    'Se connecter',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Bouton Annuler
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Continuer sans connexion',
                  style: TextStyle(
                    color: SwaTheme.textSecondary,
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
