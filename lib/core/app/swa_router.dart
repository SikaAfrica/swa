// Configuration du routeur SWA avec GoRouter
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../ui/swa_scrollable_navigation.dart';
import '../providers/auth_provider.dart';
import '../../features/properties/pages/property_search_page.dart';
import '../../features/properties/pages/property_detail_page.dart';
import '../../features/properties/pages/add_property_page.dart';
import '../../features/favorites/pages/favorites_page.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/space/presentation/pages/space_page.dart';
import '../../features/visits/pages/visits_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/subscription/pages/subscription_page.dart';
import '../../features/market/pages/market_page.dart';
import '../../features/alerts/pages/alerts_page.dart';
import '../../features/reports/pages/reports_page.dart';
import '../../features/support/pages/support_page.dart';
import '../../features/contracts/presentation/pages/contracts_page.dart';
import '../../features/analytics/pages/analytics_page.dart';
import '../../features/agent/pages/agent_onboarding_page.dart';
import '../../features/communication/presentation/pages/swa_chat_page.dart';
import '../../features/communication/data/models/swa_conversation_model.dart';
import '../../features/cargo/presentation/pages/swa_cargo_page.dart';
import '../../features/delivery/presentation/pages/swa_delivery_page.dart';
import '../../features/home/pages/swa_home_page.dart';

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier();
  ref.listen<AuthState>(authStateProvider, (prev, next) {
    refreshNotifier.notify();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      
      // Attendre l'initialisation
      if (!authState.isInitialized) {
        return null; // Continuer le chargement
      }
      
      // Rediriger selon l'état d'authentification
      final isAuthenticated = authState.isAuthenticated;
      final path = state.uri.path;
      final isLogin = path == '/login';

      // Routes publiques accessibles sans authentification
      final publicPaths = <String>{
        '/',
        '/login',
        '/property/:id',
        '/space/:agentId',
      };

      final isPublicDynamic = path.startsWith('/property/') || path.startsWith('/space/');
      final isPublic = publicPaths.contains(path) || isPublicDynamic;

      // Routes privées: nécessitent une authentification
      final privatePrefixes = <String>[
        '/favorites',
        '/visits',
        '/profile',
        '/add-property',
        '/edit-property',
        '/market/add',
        '/notifications',
        '/reports',
        '/support',
        '/settings',
        '/subscription',
        '/contracts',
        '/analytics',
        '/delivery',
        '/cargo',
        '/agent-onboarding',
        '/chat',
      ];
      final isPrivate = privatePrefixes.any((p) => path == p || path.startsWith('$p/'));

      // Si pas connecté et route privée => rediriger vers login avec next
      if (!isAuthenticated && isPrivate) {
        return '/login?next=${Uri.encodeComponent(path)}';
      }

      // Empêcher d'aller sur login quand déjà connecté
      if (isAuthenticated && isLogin) {
        final next = state.uri.queryParameters['next'];
        if (next != null && next.isNotEmpty) return next;
        return '/';
      }

      return null; // Pas de redirection
    },
    routes: [
      // Routes d'authentification (pour les invités)
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          final next = state.uri.queryParameters['next'];
          return LoginPage(next: next);
        },
      ),

      // Route principale avec navigation scrollable
      ShellRoute(
        builder: (context, state, child) {
          return SwaMainPage(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const SwaHomePage(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesPage(),
          ),
          GoRoute(
            path: '/visits',
            builder: (context, state) => VisitsPage(
              initialQuery: state.uri.queryParameters['q'],
            ),
          ),
          GoRoute(
            path: '/market',
            builder: (context, state) => const MarketPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsPage(),
          ),
          GoRoute(
            path: '/alerts',
            redirect: (_, __) => '/notifications',
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: '/support',
            builder: (context, state) => const SupportPage(),
          ),
          GoRoute(
            path: '/add-property',
            builder: (context, state) => const AddPropertyPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/subscription',
            builder: (context, state) => const SubscriptionPage(),
          ),
          GoRoute(
            path: '/contracts',
            builder: (context, state) => const ContractsPage(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsPage(),
          ),
          GoRoute(
            path: '/delivery',
            builder: (context, state) => const SwaDeliveryPage(),
          ),
          GoRoute(
            path: '/cargo',
            builder: (context, state) => const SwaCargoPage(),
          ),
          GoRoute(
            path: '/agent-onboarding',
            builder: (context, state) => const AgentOnboardingPage(),
          ),
          GoRoute(
            path: '/chat/:conversationId',
            builder: (context, state) {
              final conversationId = state.pathParameters['conversationId']!;
              // TODO: Récupérer la conversation depuis le backend via SwaChatRepository
              // Pour l'instant, on utilise une conversation fictive
              final conversation = SwaConversation(
                id: conversationId,
                participantId: 'agent_123',
                participantName: 'Agent Immobilier',
                lastMessage: '',
                createdAt: DateTime.now().toIso8601String(),
                type: 'swa_property',
                context: {},
                propertyId: 'prop_123',
                propertyTitle: 'Villa Marcory',
              );
              return SwaChatPage(conversation: conversation);
            },
          ),
          GoRoute(
            path: '/cargo',
            builder: (context, state) => const SwaCargoPage(),
          ),
        ],
      ),
      
      // Routes de détails (sans navigation bottom)
      GoRoute(
        path: '/property/:id',
        builder: (context, state) {
          final propertyId = state.pathParameters['id']!;
          return PropertyDetailPage(propertyId: propertyId);
        },
      ),

      GoRoute(
        path: '/space/:agentId',
        builder: (context, state) {
          final agentId = state.pathParameters['agentId']!;
          final highlightPropertyId = state.uri.queryParameters['highlight_property_id'];
          return SpacePage(agentId: agentId, highlightPropertyId: highlightPropertyId);
        },
      ),

      GoRoute(
        path: '/edit-property/:id',
        builder: (context, state) {
          final propertyId = state.pathParameters['id']!;
          return AddPropertyPage(propertyId: propertyId);
        },
      ),
    ],
  );
});

// Widget principal avec navigation scrollable SWA
class SwaMainPage extends StatefulWidget {
  final Widget child;
  
  const SwaMainPage({super.key, required this.child});

  @override
  State<SwaMainPage> createState() => _SwaMainPageState();
}

class _SwaMainPageState extends State<SwaMainPage> {
  int _currentIndex = 0;

  int _indexFromLocation(String location) {
    if (location.startsWith('/market')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    _currentIndex = _indexFromLocation(location);

    return SwaScrollableNavigation(
      currentIndex: _currentIndex,
      onIndexChanged: (index) {
        // Index 1 = Publier : action gérée dans SwaScrollableNavigation._handlePublish
        if (index == 1) return;
        setState(() => _currentIndex = index);
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 2:
            context.go('/market');
            break;
        }
      },
      navItems: SwaNavConfig.navItems,
      child: widget.child,
    );
  }
}
