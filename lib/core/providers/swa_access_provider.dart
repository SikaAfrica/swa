import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../config/swa_environment.dart';
import '../services/token_storage.dart';
import 'auth_provider.dart';

class SwaAccess {
  final bool canPublish;
  final String? role;
  final String? spaceId;
  final String? spaceName;

  const SwaAccess({
    required this.canPublish,
    this.role,
    this.spaceId,
    this.spaceName,
  });

  factory SwaAccess.denied() => const SwaAccess(canPublish: false);

  String get roleLabel {
    switch (role) {
      case 'owner': return 'Owner SWA';
      case 'sika_team': return 'Équipe Sîka';
      case 'admin': return 'Admin';
      case 'agent': return 'Agent';
      default: return role ?? 'Aucun';
    }
  }
}

/// Provider qui vérifie si l'utilisateur connecté peut publier dans SWA.
/// Dépend de authStateProvider pour se recalculer à la connexion/déconnexion.
final swaAccessProvider = FutureProvider<SwaAccess>((ref) async {
  final authState = ref.watch(authStateProvider);
  if (!authState.isAuthenticated) return SwaAccess.denied();

  try {
    final token = await TokenStorage().readAccessToken();
    if (token == null || token.isEmpty) return SwaAccess.denied();

    final uri = Uri.parse(
      '${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/me/access',
    );
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return SwaAccess(
        canPublish: data['can_publish'] as bool? ?? false,
        role: data['role'] as String?,
        spaceId: data['space_id'] as String?,
        spaceName: data['space_name'] as String?,
      );
    }
    return SwaAccess.denied();
  } catch (e) {
    return SwaAccess.denied();
  }
});
