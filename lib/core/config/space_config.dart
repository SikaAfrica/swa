import 'package:flutter/material.dart';

/// Métadonnées pour un espace de navigation
class SpaceMeta {
  final String key;
  final String label;
  final IconData icon;
  final String route;
  final Color color;
  final String description;

  const SpaceMeta({
    required this.key,
    required this.label,
    required this.icon,
    required this.route,
    required this.color,
    this.description = '',
  });
}

/// Configuration des espaces pour SWA
class SpaceConfig {
  static const List<SpaceMeta> spaces = [
    SpaceMeta(
      key: 'home',
      label: 'Accueil',
      icon: Icons.home,
      route: '/',
      color: Colors.blue,
      description: 'Page d\'accueil SWA',
    ),
    SpaceMeta(
      key: 'search',
      label: 'Recherche',
      icon: Icons.search,
      route: '/search',
      color: Colors.blue,
      description: 'Recherche de biens',
    ),
    SpaceMeta(
      key: 'favorites',
      label: 'Favoris',
      icon: Icons.favorite,
      route: '/favorites',
      color: Colors.blue,
      description: 'Biens favoris',
    ),
    SpaceMeta(
      key: 'history',
      label: 'Historique',
      icon: Icons.history,
      route: '/history',
      color: Colors.blue,
      description: 'Historique des recherches',
    ),
    SpaceMeta(
      key: 'profile',
      label: 'Profil',
      icon: Icons.person,
      route: '/profile',
      color: Colors.blue,
      description: 'Profil utilisateur',
    ),
  ];

  /// Récupère les espaces de navigation pour une application donnée
  static List<SpaceMeta> getNavigationSpaces(String currentSpace) {
    return spaces;
  }

  /// Récupère un espace par sa clé
  static SpaceMeta? getSpaceByKey(String key) {
    try {
      return spaces.firstWhere((space) => space.key == key);
    } catch (e) {
      return null;
    }
  }

  /// Récupère les espaces principaux SIKA
  static List<SpaceMeta> getMainSikaSpaces() {
    return [
      const SpaceMeta(
        key: 'idjowle',
        label: 'Idjowlê',
        icon: Icons.chat_bubble_outline,
        route: '/idjowle',
        color: Colors.blue,
        description: 'Espace de communication',
      ),
      const SpaceMeta(
        key: 'djassi',
        label: 'Djassi',
        icon: Icons.newspaper,
        route: '/djassi',
        color: Colors.orange,
        description: 'Espace professionnel',
      ),
      const SpaceMeta(
        key: 'djuman',
        label: 'Djuman',
        icon: Icons.people,
        route: '/djuman',
        color: Colors.purple,
        description: 'Espace communautaire',
      ),
    ];
  }

  /// Récupère les applications satellites
  static List<SpaceMeta> getSatelliteApps() {
    return [
      const SpaceMeta(
        key: 'loto',
        label: 'LOTO',
        icon: Icons.local_shipping,
        route: '/loto',
        color: Colors.red,
        description: 'Transport et logistique',
      ),
      const SpaceMeta(
        key: 'atta',
        label: 'ATTA',
        icon: Icons.storefront,
        route: '/atta',
        color: Colors.orange,
        description: 'Commerce et vente',
      ),
      const SpaceMeta(
        key: 'diwle',
        label: 'DIWLÊ',
        icon: Icons.restaurant,
        route: '/diwle',
        color: Colors.green,
        description: 'Restaurant et gastronomie',
      ),
      const SpaceMeta(
        key: 'swa',
        label: 'SWA',
        icon: Icons.home_work,
        route: '/swa',
        color: Colors.blue,
        description: 'Immobilier et propriétés',
      ),
    ];
  }
}
