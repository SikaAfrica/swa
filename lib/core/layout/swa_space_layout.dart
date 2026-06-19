import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ui/app_bottom_nav_bar.dart';

/// Layout spécifique pour SWA - Navigation interne
class SwaSpaceLayout extends ConsumerStatefulWidget {
  final Widget child;
  final String currentRoute;

  const SwaSpaceLayout({
    super.key,
    required this.child,
    this.currentRoute = '/',
  });

  @override
  ConsumerState<SwaSpaceLayout> createState() => _SwaSpaceLayoutState();
}

class _SwaSpaceLayoutState extends ConsumerState<SwaSpaceLayout> {
  bool _showSideMenu = false;
  bool _showNotifications = false;
  int _unreadCount = 2; // Exemple de notifications non lues

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Contenu principal
          Column(
            children: [
              Expanded(child: widget.child),
              // Navigation en bas
              AppBottomNavBar(
                currentSpace: 'swa',
                onPlusPress: _toggleSideMenu,
                onNotificationPress: _toggleNotifications,
                showSideMenu: _showSideMenu,
                showNotifications: _showNotifications,
                unreadCount: _unreadCount,
              ),
            ],
          ),
          
          // Overlay du menu latéral
          if (_showSideMenu)
            Positioned(
              right: 0,
              top: 0,
              bottom: 60, // Hauteur de la navigation
              child: Container(
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 0,
                      offset: const Offset(-2, 0),
                    ),
                  ],
                ),
                child: _buildSideMenu(),
              ),
            ),
          
          // Overlay des notifications
          if (_showNotifications)
            Positioned(
              left: 0,
              top: 0,
              bottom: 60, // Hauteur de la navigation
              child: Container(
                width: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 0,
                      offset: const Offset(2, 0),
                    ),
                  ],
                ),
                child: _buildNotificationsPanel(),
              ),
            ),
        ],
      ),
    );
  }

  void _toggleSideMenu() {
    setState(() {
      _showSideMenu = !_showSideMenu;
      if (_showSideMenu) _showNotifications = false;
    });
  }

  void _toggleNotifications() {
    setState(() {
      _showNotifications = !_showNotifications;
      if (_showNotifications) _showSideMenu = false;
    });
  }

  Widget _buildSideMenu() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.home_work, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              const Text(
                'SWA Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _toggleSideMenu,
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMenuItem(Icons.home, 'Accueil', '/'),
              _buildMenuItem(Icons.search, 'Recherche', '/search'),
              _buildMenuItem(Icons.favorite, 'Favoris', '/favorites'),
              _buildMenuItem(Icons.history, 'Historique', '/history'),
              _buildMenuItem(Icons.person, 'Profil', '/profile'),
              _buildMenuItem(Icons.settings, 'Paramètres', '/settings'),
              _buildMenuItem(Icons.help, 'Aide', '/help'),
              _buildMenuItem(Icons.logout, 'Déconnexion', '/logout'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title),
      onTap: () {
        // Navigation logic here
        _toggleSideMenu();
      },
    );
  }

  Widget _buildNotificationsPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange,
            borderRadius: const BorderRadius.only(
              bottomRight: Radius.circular(12),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Notifications',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _toggleNotifications,
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildNotificationItem(
                'Nouveau bien disponible',
                'Appartement 3 pièces à Cocody',
                'Il y a 10 min',
                true,
              ),
              _buildNotificationItem(
                'Visite confirmée',
                'Votre visite est programmée demain',
                'Il y a 1h',
                true,
              ),
              _buildNotificationItem(
                'Prix mis à jour',
                'Le prix du bien a été réduit',
                'Il y a 2h',
                false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationItem(String title, String message, String time, bool isUnread) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnread ? Colors.orange.withOpacity(0.1) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: isUnread ? Border.all(color: Colors.orange.withOpacity(0.3)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                    color: isUnread ? Colors.orange : Colors.black87,
                  ),
                ),
              ),
              if (isUnread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
