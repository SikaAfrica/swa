// Onboarding SWA Premium - Introduction élégante à l'application
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/animations/swa_animations.dart';

/// Étape d'onboarding
class OnboardingStep {
  final String title;
  final String description;
  final String imagePath;
  final IconData icon;

  const OnboardingStep({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.icon,
  });
}

/// Étapes d'onboarding SWA
final List<OnboardingStep> swaOnboardingSteps = [
  OnboardingStep(
    title: 'Trouvez votre chez-vous',
    description: 'Des milliers de propriétés à louer ou acheter dans toute l\'Afrique. Votre futur logement est à portée de clic.',
    imagePath: 'assets/images/onboarding_home.png',
    icon: Icons.home_outlined,
  ),
  OnboardingStep(
    title: 'Visites virtuelles',
    description: 'Découvrez les propriétés depuis chez vous avec nos visites virtuelles en haute définition.',
    imagePath: 'assets/images/onboarding_virtual.png',
    icon: Icons.videocam_outlined,
  ),
  OnboardingStep(
    title: 'Agents de confiance',
    description: 'Nos agents immobiliers certifiés vous accompagnent à chaque étape de votre projet.',
    imagePath: 'assets/images/onboarding_agent.png',
    icon: Icons.verified_user_outlined,
  ),
  OnboardingStep(
    title: 'Contrats sécurisés',
    description: 'Génération automatique de contrats et signatures électroniques pour des transactions sécurisées.',
    imagePath: 'assets/images/onboarding_contract.png',
    icon: Icons.description_outlined,
  ),
];

/// Provider pour l'état d'onboarding
final onboardingCompletedProvider = Provider<bool>((ref) {
  // Cette valeur sera chargée depuis SharedPreferences
  return false;
});

/// Page d'onboarding SWA
class SwaOnboardingPage extends ConsumerStatefulWidget {
  const SwaOnboardingPage({super.key});

  @override
  ConsumerState<SwaOnboardingPage> createState() => _SwaOnboardingPageState();
}

class _SwaOnboardingPageState extends ConsumerState<SwaOnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('swa_onboarding_completed', true);
    
    if (mounted) {
      context.go('/');
    }
  }

  void _nextPage() {
    if (_currentPage < swaOnboardingSteps.length - 1) {
      _pageController.nextPage(
        duration: SwaTheme.durationNormal,
        curve: SwaTheme.curveEaseInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? SwaTheme.background : SwaTheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(SwaTheme.spacingLg),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(
                    'Passer',
                    style: TextStyle(
                      color: SwaTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: swaOnboardingSteps.length,
                itemBuilder: (context, index) {
                  return _OnboardingStepContent(
                    step: swaOnboardingSteps[index],
                    isLast: index == swaOnboardingSteps.length - 1,
                  );
                },
              ),
            ),
            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SwaTheme.spacingLg,
                vertical: SwaTheme.spacingMd,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  swaOnboardingSteps.length,
                  (index) => AnimatedContainer(
                    duration: SwaTheme.durationFast,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? SwaTheme.primary
                          : SwaTheme.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            // Action button
            Padding(
              padding: const EdgeInsets.all(SwaTheme.spacingLg),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwaTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: SwaTheme.borderRadiusMedium,
                    ),
                  ),
                  child: Text(
                    _currentPage == swaOnboardingSteps.length - 1
                        ? 'Commencer'
                        : 'Suivant',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contenu d'une étape d'onboarding
class _OnboardingStepContent extends StatelessWidget {
  final OnboardingStep step;
  final bool isLast;

  const _OnboardingStepContent({
    required this.step,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(SwaTheme.spacingXl),
      child: SwaAnimations.fadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            _buildIllustration(step, isDark),
            const SizedBox(height: SwaTheme.spacingXxl),
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: SwaTheme.primaryGradient,
                borderRadius: SwaTheme.borderRadiusXLarge,
              ),
              child: Icon(
                step.icon,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: SwaTheme.spacingLg),
            // Title
            Text(
              step.title,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: SwaTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SwaTheme.spacingMd),
            // Description
            Text(
              step.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: SwaTheme.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration(OnboardingStep step, bool isDark) {
    // Placeholder pour l'illustration - remplacer par des images réelles
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: isDark ? SwaTheme.surfaceVariant : SwaTheme.background,
        borderRadius: SwaTheme.borderRadiusXLarge,
        border: Border.all(color: SwaTheme.border),
      ),
      child: Center(
        child: Icon(
          step.icon,
          size: 120,
          color: SwaTheme.primary.withOpacity(0.3),
        ),
      ),
    );
  }
}

/// Widget pour vérifier et afficher l'onboarding si nécessaire
class SwaOnboardingWrapper extends ConsumerWidget {
  final Widget child;

  const SwaOnboardingWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<bool>(
      future: _checkOnboardingStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final isCompleted = snapshot.data ?? false;
        
        if (!isCompleted) {
          return const SwaOnboardingPage();
        }

        return child;
      },
    );
  }

  Future<bool> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('swa_onboarding_completed') ?? false;
  }
}

/// Widget pour réinitialiser l'onboarding (pour les tests)
class SwaResetOnboarding extends StatelessWidget {
  const SwaResetOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('swa_onboarding_completed');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Onboarding réinitialisé')),
          );
        }
      },
      child: const Text('Réinitialiser l\'onboarding'),
    );
  }
}
