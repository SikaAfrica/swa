// Page de profil SWA
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/swa_app_bar.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/config/swa_environment.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _picker = ImagePicker();
  bool _uploadingAvatar = false;
  bool _uploadingCover = false;

  Future<void> _pickAndUpload({required bool isCover}) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: isCover ? 1280 : 512,
    );
    if (picked == null) return;

    setState(() {
      if (isCover) _uploadingCover = true;
      else _uploadingAvatar = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final bytes = await picked.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: picked.name,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });
      final uploadRes = await dio.post('/swa/upload', data: formData);
      final mediaUrl = uploadRes.data['media_url'] as String?;
      if (mediaUrl == null) throw Exception('Upload échoué');

      await dio.put('/swa/agents/me', data: {
        if (isCover) 'cover_image': mediaUrl
        else 'avatar': mediaUrl,
      });

      ref.invalidate(swaMyAgentProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isCover ? 'Photo de couverture mise à jour' : 'Photo de profil mise à jour'),
            backgroundColor: SwaTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() {
        _uploadingAvatar = false;
        _uploadingCover = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
            tooltip: 'Paramètres',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(swaMyAgentProvider);
          ref.invalidate(swaFavoritesProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildProfileHeader(),
              Padding(
                padding: SwaTheme.paddingMedium,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildProfileStats(),
                    const SizedBox(height: 24),
                    _buildProfileMenu(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final agent = ref.watch(swaMyAgentProvider).valueOrNull;
    final coverUrl = agent?['cover_image'] as String?;
    final avatarUrl = (agent?['avatar'] as String?) ?? user?.avatar;

    return SizedBox(
      width: double.infinity,
      child: Stack(
      fit: StackFit.passthrough,
      children: [
          // ── Arrière-plan : photo de couverture ou dégradé ──────────
          Positioned.fill(
            child: coverUrl != null && coverUrl.isNotEmpty
                ? Image.network(
                    SwaAppConfig.mediaUrl(coverUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _coverGradient(),
                  )
                : _coverGradient(),
          ),

          // ── Overlay sombre pour lisibilité ─────────────────────────
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Bouton modifier couverture (coin haut droit) ────────────
          if (authState.isAuthenticated)
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => _pickAndUpload(isCover: true),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.50),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _uploadingCover
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                ),
              ),
            ),

          // ── Contenu — taille naturelle, détermine la hauteur du Stack
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar avec bouton caméra
                GestureDetector(
                  onTap: authState.isAuthenticated ? () => _pickAndUpload(isCover: false) : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        child: CircleAvatar(
                          radius: 44,
                          backgroundColor: SwaTheme.primary.withValues(alpha: 0.15),
                          backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                              ? NetworkImage(SwaAppConfig.mediaUrl(avatarUrl))
                              : null,
                          child: avatarUrl == null || avatarUrl.isEmpty
                              ? Icon(Icons.person, size: 44, color: SwaTheme.primary)
                              : null,
                        ),
                      ),
                      if (authState.isAuthenticated)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: SwaTheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: _uploadingAvatar
                                ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.camera_alt, color: Colors.white, size: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Nom
                Text(
                  user?.name ?? 'Utilisateur SWA',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black45)],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                // Email
                Text(
                  user?.email ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                    shadows: const [Shadow(blurRadius: 3, color: Colors.black45)],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                // Boutons
                if (!authState.isAuthenticated)
                  ElevatedButton.icon(
                    onPressed: () => context.push('/login'),
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Se connecter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: SwaTheme.primary,
                    ),
                  )
                else
                  Tooltip(
                    message: 'Déconnexion',
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        border: Border.all(color: Colors.white54),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => ref.read(authStateProvider.notifier).logout(),
                        icon: const Icon(Icons.logout, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
      ),
    );
  }

  Widget _coverGradient() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            SwaTheme.primary,
            SwaTheme.primary.withValues(alpha: 0.6),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStats() {
    return Container(
      padding: SwaTheme.paddingMedium,
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistiques',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  title: 'Favoris',
                  value: '${(ref.watch(swaFavoritesNotifierProvider).valueOrNull ?? []).length}',
                  icon: Icons.favorite_outline,
                  color: SwaTheme.error,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  title: 'Recherches',
                  value: '45',
                  icon: Icons.search_outlined,
                  color: SwaTheme.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  title: 'Visites',
                  value: '${(ref.watch(swaVisitsNotifierProvider).valueOrNull ?? []).length}',
                  icon: Icons.visibility_outlined,
                  color: SwaTheme.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  title: 'Messages',
                  value: '23',
                  icon: Icons.message_outlined,
                  color: SwaTheme.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: SwaTheme.paddingMedium,
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: SwaTheme.borderRadius,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: SwaTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: SwaTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenu() {
    final menuItems = [
      SwaProfileMenuItem(
        title: 'Mes Favoris',
        subtitle: 'Propriétés sauvegardées',
        icon: Icons.favorite_outline,
        color: SwaTheme.error,
        onTap: () => context.go('/favorites'),
      ),
      SwaProfileMenuItem(
        title: 'Mes Recherches',
        subtitle: 'Historique des recherches',
        icon: Icons.history,
        color: SwaTheme.info,
        onTap: () => context.go('/'),
      ),
      SwaProfileMenuItem(
        title: 'Mes Visites',
        subtitle: 'Visites programmées',
        icon: Icons.calendar_today_outlined,
        color: SwaTheme.success,
        onTap: () => context.go('/visits'),
      ),
      SwaProfileMenuItem(
        title: 'Messages',
        subtitle: 'Conversations IDJOWLE',
        icon: Icons.chat_outlined,
        color: SwaTheme.warning,
        onTap: () => context.push('/notifications'),
      ),
      SwaProfileMenuItem(
        title: 'Paramètres',
        subtitle: 'Préférences et configuration',
        icon: Icons.settings_outlined,
        color: SwaTheme.textSecondary,
        onTap: () => context.go('/settings'),
      ),
      SwaProfileMenuItem(
        title: 'Aide',
        subtitle: 'Support et FAQ',
        icon: Icons.help_outline,
        color: SwaTheme.textSecondary,
        onTap: () => context.go('/support'),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        children: menuItems.map((item) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: menuItems.indexOf(item) == menuItems.length - 1 ? 16 : 0,
          ),
          child: item,
        )).toList(),
      ),
    );
  }
}

class SwaProfileMenuItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const SwaProfileMenuItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: SwaTheme.paddingMedium,
        decoration: BoxDecoration(
          color: SwaTheme.surfaceVariant,
          borderRadius: SwaTheme.borderRadius,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: SwaTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: SwaTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: SwaTheme.textTertiary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
