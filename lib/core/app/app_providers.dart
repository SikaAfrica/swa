import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Providers pour l'application SWA
final appNameProvider = Provider<String>((ref) => 'SWA');
final appDescriptionProvider = Provider<String>((ref) => 'Immobilier');
final appColorProvider = Provider<Color>((ref) => Colors.blue);
final appIconProvider = Provider<String>((ref) => 'home');

// Provider pour l'intégration avec SÎKA
final sikaIntegrationProvider = Provider<bool>((ref) => true);
