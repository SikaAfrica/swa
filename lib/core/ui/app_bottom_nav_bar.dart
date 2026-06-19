import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/space_config.dart';

/// Navigation bar globale pour toutes les applications SIKA
class AppBottomNavBar extends StatelessWidget {
  final VoidCallback? onPlusPress;
  final VoidCallback? onNotificationPress;
  final bool showSideMenu;
  final bool showNotifications;
  final int unreadCount;
  final String currentSpace;

  const AppBottomNavBar({
    super.key,
    this.onPlusPress,
    this.onNotificationPress,
    this.showSideMenu = false,
    this.showNotifications = false,
    this.unreadCount = 0,
    this.currentSpace = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.0, // Hauteur standard mobile
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Bouton Notifications
            _buildNotificationButton(context),
            
            // Espace vide pour centrer les boutons
            const Expanded(child: SizedBox()),
            
            // Bouton Plus
            _buildPlusButton(context),
          ],
        ),
      ),
    );
  }

  /// Bouton de notifications mobile
  Widget _buildNotificationButton(BuildContext context) {
    return GestureDetector(
      onTap: onNotificationPress,
      child: Container(
        width: 50.0,
        height: 60.0,
        child: Stack(
          children: [
            Center(
              child: Icon(
                Icons.notifications_outlined,
                size: 24.0,
                color: Colors.grey[600],
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 12.0,
                right: 12.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    unreadCount > 99 ? '99+' : unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }


  /// Bouton Plus mobile
  Widget _buildPlusButton(BuildContext context) {
    return GestureDetector(
      onTap: onPlusPress,
      child: Container(
        width: 50.0,
        height: 60.0,
        child: Center(
          child: Icon(
            showSideMenu ? Icons.close : Icons.add_circle_outline,
            size: 24.0,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }
}
