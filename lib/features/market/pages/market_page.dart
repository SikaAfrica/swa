// Page Market SWA — Marketplace matériaux, meubles et équipements maison
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/services/token_storage.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/providers/swa_access_provider.dart';
import '../../../core/services/auth_token_coordinator.dart';
import '../../../core/widgets/swa_app_bar.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/widgets/swa_image_viewer.dart';
import '../../../core/ui/swa_scrollable_navigation.dart';
import '../../../features/auth/presentation/widgets/auth_required_bottom_sheet.dart';
import '../../../features/communication/presentation/pages/swa_chat_page.dart';
import '../../../features/communication/data/models/swa_conversation_model.dart';

// ─── Modèle Article Market ────────────────────────────────────────────────────

class MarketItem {
  final String itemId;
  final String sellerId;
  final String sellerName;
  final String title;
  final String description;
  final String category;
  final double price;
  final String currency;
  final String condition;
  final List<String> images;
  final String city;
  final String phone;
  final String status;
  final int viewCount;

  const MarketItem({
    required this.itemId,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.currency,
    required this.condition,
    required this.images,
    required this.city,
    required this.phone,
    required this.status,
    required this.viewCount,
  });

  factory MarketItem.fromJson(Map<String, dynamic> j) => MarketItem(
    itemId: j['item_id'] as String? ?? '',
    sellerId: j['seller_id'] as String? ?? '',
    sellerName: j['seller_name'] as String? ?? '',
    title: j['title'] as String? ?? '',
    description: j['description'] as String? ?? '',
    category: j['category'] as String? ?? 'other',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    currency: j['currency'] as String? ?? 'XOF',
    condition: j['condition'] as String? ?? 'used',
    images: List<String>.from(j['images'] ?? []),
    city: j['city'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
    status: j['status'] as String? ?? 'active',
    viewCount: (j['view_count'] as num?)?.toInt() ?? 0,
  );
}

// ─── Categories ───────────────────────────────────────────────────────────────

const _categories = [
  {'id': 'all',           'label': 'Tout',             'icon': Icons.grid_view},
  {'id': 'furniture',     'label': 'Meubles',          'icon': Icons.chair_outlined},
  {'id': 'appliances',    'label': 'Électroménager',   'icon': Icons.kitchen_outlined},
  {'id': 'construction',  'label': 'Construction',     'icon': Icons.construction_outlined},
  {'id': 'decor',         'label': 'Décoration',       'icon': Icons.palette_outlined},
  {'id': 'plumbing',      'label': 'Plomberie',        'icon': Icons.plumbing_outlined},
  {'id': 'electrical',    'label': 'Électricité',      'icon': Icons.electrical_services_outlined},
  {'id': 'tools',         'label': 'Outillage',        'icon': Icons.build_outlined},
  {'id': 'flooring',      'label': 'Revêtement',       'icon': Icons.layers_outlined},
  {'id': 'lighting',      'label': 'Luminaires',       'icon': Icons.light_outlined},
  {'id': 'garden',        'label': 'Jardin',           'icon': Icons.grass_outlined},
  {'id': 'security',      'label': 'Sécurité',         'icon': Icons.security_outlined},
  {'id': 'other',         'label': 'Autre',            'icon': Icons.category_outlined},
];

// ─── Provider ─────────────────────────────────────────────────────────────────

typedef _MarketKey = ({String category, String query});

final _marketItemsProvider = FutureProvider.family<List<MarketItem>, _MarketKey>((ref, key) async {
  try {
    final base = SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final params = <String, String>{};
    if (key.category != 'all') params['category'] = key.category;
    if (key.query.isNotEmpty) params['search'] = key.query;
    final uri = Uri.parse('$base/swa/market/items').replace(queryParameters: params.isEmpty ? null : params);
    final response = await http.get(uri);
    final data = json.decode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List? ?? [];
    return items.map((e) => MarketItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  } catch (e) {
    print('[Market] Erreur provider: $e');
    return [];
  }
});

// ─── Page ─────────────────────────────────────────────────────────────────────

class MarketPage extends ConsumerStatefulWidget {
  const MarketPage({super.key});

  @override
  ConsumerState<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends ConsumerState<MarketPage> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(swaMarketSearchQueryProvider);
    final itemsAsync = ref.watch(_marketItemsProvider((category: _category, query: searchQuery)));

    return Scaffold(
      backgroundColor: SwaTheme.background,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(_marketItemsProvider((category: _category, query: ref.read(swaMarketSearchQueryProvider)))),
        child: CustomScrollView(
          slivers: [
            // Logo — disparaît au scroll
            SliverAppBar(
              pinned: false,
              floating: true,
              snap: false,
              toolbarHeight: 66,
              backgroundColor: SwaTheme.surface,
              elevation: 0,
              scrolledUnderElevation: 0,
              shadowColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              centerTitle: true,
              title: Image.asset(
                'assets/images/logo.png',
                height: 64,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Text('SWA', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              actions: const [],
            ),
            // Onglets catégories — sticky
            SliverPersistentHeader(
              pinned: true,
              delegate: SwaHeaderDelegate(height: 64, child: _buildCategoryBar()),
            ),
            // Stats bar — sticky sous les onglets
            SliverPersistentHeader(
              pinned: true,
              delegate: SwaHeaderDelegate(height: 36, child: _buildStatsBar(itemsAsync, searchQuery)),
            ),
            // Contenu
            itemsAsync.when(
              loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverFillRemaining(child: _buildError(() => ref.invalidate(_marketItemsProvider((category: _category, query: searchQuery))))),
              data: (items) => items.isEmpty
                  ? SliverFillRemaining(child: _buildEmpty())
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _MarketCard(item: items[i]),
                          childCount: items.length,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    final isAuth = ref.read(authStateProvider).isAuthenticated;
    if (!isAuth) {
      context.push('/login?next=/market');
      return;
    }
    // Vérifier l'accès SWA (owner / équipe owner / équipe Sîka)
    final accessAsync = ref.read(swaAccessProvider);
    accessAsync.when(
      data: (access) {
        if (!access.canPublish) {
          _showAccessDeniedDialog(context);
          return;
        }
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const MarketAddItemSheet(),
        );
      },
      loading: () {
        // Attendre la résolution puis relancer
        ref.read(swaAccessProvider.future).then((access) {
          if (!context.mounted) return;
          if (!access.canPublish) {
            _showAccessDeniedDialog(context);
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const MarketAddItemSheet(),
            );
          }
        });
      },
      error: (_, __) => _showAccessDeniedDialog(context),
    );
  }

  void _showAccessDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: SwaTheme.error),
            const SizedBox(width: 10),
            const Text('Accès restreint'),
          ],
        ),
        content: const Text(
          "La publication d'articles est réservée aux owners SWA, "
          "aux membres d'une équipe SWA ou aux membres de l'équipe Sîka.\n\n"
          "Contactez un administrateur pour obtenir l'accès.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar() {
    return Container(
      color: SwaTheme.surface,
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, i) {
          final cat = _categories[i];
          final selected = _category == cat['id'];
          return GestureDetector(
            onTap: () => setState(() => _category = cat['id'] as String),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 6),
                Icon(
                  cat['icon'] as IconData,
                  size: 22,
                  color: selected ? SwaTheme.primary : SwaTheme.textSecondary,
                ),
                const SizedBox(height: 3),
                Text(
                  cat['label'] as String,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? SwaTheme.primary : SwaTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 2,
                  width: selected ? 24 : 0,
                  decoration: BoxDecoration(
                    color: SwaTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsBar(AsyncValue<List<MarketItem>> itemsAsync, String query) {
    final count = itemsAsync.whenOrNull(data: (l) => l.length) ?? 0;
    return Container(
      color: SwaTheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          if (query.isNotEmpty) ...
            [
              Icon(Icons.search, size: 13, color: SwaTheme.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text('"$query" — $count résultat${count > 1 ? 's' : ''}',
                    style: TextStyle(fontSize: 12, color: SwaTheme.primary), overflow: TextOverflow.ellipsis),
              ),
              GestureDetector(
                onTap: () => ref.read(swaMarketSearchQueryProvider.notifier).state = '',
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(Icons.close, size: 14, color: SwaTheme.primary),
                ),
              ),
            ]
          else
            Text('$count article${count > 1 ? 's' : ''} disponible${count > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
          const Spacer(),
          Icon(Icons.sort, size: 14, color: SwaTheme.textTertiary),
          const SizedBox(width: 4),
          Text('Récents', style: TextStyle(fontSize: 11, color: SwaTheme.textTertiary)),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_outlined, size: 56, color: SwaTheme.textTertiary),
          const SizedBox(height: 12),
          Text('Aucun article dans cette catégorie',
              style: TextStyle(color: SwaTheme.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Soyez le premier à vendre ici !',
              style: TextStyle(color: SwaTheme.textTertiary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildError(VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: SwaTheme.error),
          const SizedBox(height: 12),
          Text('Erreur de chargement',
              style: TextStyle(color: SwaTheme.textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            style: ElevatedButton.styleFrom(
                backgroundColor: SwaTheme.primary, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ─── Carte Article Market ─────────────────────────────────────────────────────

class _MarketCard extends StatelessWidget {
  final MarketItem item;

  const _MarketCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final hasImage = item.images.isNotEmpty;
    final conditionColor = item.condition == 'new' ? SwaTheme.success : SwaTheme.warning;
    final conditionLabel = item.condition == 'new' ? 'Neuf' : item.condition == 'refurbished' ? 'Rénové' : 'Occasion';

    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        decoration: BoxDecoration(
          color: SwaTheme.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    hasImage
                        ? Image.network(SwaAppConfig.mediaUrl(item.images.first), fit: BoxFit.cover,
                            errorBuilder: (_, err, __) {
                              print('[Market] Image erreur: $err | url=${SwaAppConfig.mediaUrl(item.images.first)}');
                              return _placeholder();
                            })
                        : _placeholder(),
                    Positioned(
                      top: 8, left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: conditionColor.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(conditionLabel, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Infos
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: SwaTheme.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(_formatPrice(item.price, item.currency), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: SwaTheme.primary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 10, color: SwaTheme.textTertiary),
                      const SizedBox(width: 2),
                      Expanded(child: Text(item.city, style: TextStyle(fontSize: 10, color: SwaTheme.textTertiary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemDetailSheet(item: item),
    );
  }

  Widget _placeholder() {
    return Container(
      color: SwaTheme.background,
      child: Center(child: Icon(Icons.storefront_outlined, size: 32, color: SwaTheme.textTertiary)),
    );
  }

  String _formatPrice(double price, String currency) {
    if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M $currency';
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(0)}k $currency';
    return '${price.toStringAsFixed(0)} $currency';
  }
}

// ─── Détail Article ───────────────────────────────────────────────────────────

class _ItemDetailSheet extends ConsumerStatefulWidget {
  final MarketItem item;
  const _ItemDetailSheet({required this.item});

  @override
  ConsumerState<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends ConsumerState<_ItemDetailSheet> {
  bool _deleting = false;
  int _currentIndex = 0;
  bool _descExpanded = false;
  String? _currentUserId;
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    // Lire depuis TokenStorage directement (source de vérité)
    final token = await TokenStorage().readAccessToken();
    if (token == null || token.isEmpty) return;
    try {
      final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/auth/me');
      final response = await http.get(uri, headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        final body = json.decode(response.body) as Map<String, dynamic>;
        // /auth/me retourne {"status":"success","user":{...}} — extraire le sous-objet user
        final userData = (body['user'] ?? body) as Map<String, dynamic>;
        final uid = (userData['id'] ?? userData['_id'])?.toString();
        print('[Market] _loadCurrentUserId: uid=$uid sellerId=${widget.item.sellerId}');
        if (uid != null && mounted) setState(() => _currentUserId = uid);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Supprimer l\'article'),
        content: const Text('Cette action est irréversible. Confirmer la suppression ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogCtx).pop(false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text('Supprimer', style: TextStyle(color: SwaTheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _deleting = true);
    try {
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/market/items/${widget.item.itemId}');
      final response = await http.delete(uri, headers: {
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      });
      if (response.statusCode == 200) {
        ref.invalidate(_marketItemsProvider);  // invalide toute la family
        if (context.mounted) Navigator.of(context).pop();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Article supprimé'), backgroundColor: SwaTheme.success),
          );
        }
      } else {
        throw Exception('Erreur (${response.statusCode})');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _edit(BuildContext context) {
    Navigator.of(context).pop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MarketEditItemSheet(item: widget.item),
    );
  }

  Future<void> _contactSellerViaChat(BuildContext context) async {
    if (widget.item.sellerId.isEmpty) return;

    if (_currentUserId != null && _currentUserId == widget.item.sellerId) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vous ne pouvez pas contacter votre propre article')),
        );
      }
      return;
    }

    final authState = ref.read(authStateProvider);
    if (!authState.isAuthenticated) {
      await AuthRequiredBottomSheet.show(context);
      return;
    }

    // S'assurer que le token est frais avant d'appeler l'API
    final freshToken = await AuthTokenCoordinator.ensureFreshAccessToken();
    if (freshToken == null || freshToken.isEmpty) {
      if (context.mounted) {
        await AuthRequiredBottomSheet.show(context);
      }
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Ouverture de la conversation...')),
    );

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/idjowle/conversations/',
        queryParameters: {
          'participant_id': widget.item.sellerId,
          'brand_type': 'market',
          'brand_id': widget.item.itemId,
          'brand_space': 'swa',
          'product_id': widget.item.itemId,
          'product_type': 'market_item',
          'product_title': widget.item.title,
          if (widget.item.images.isNotEmpty) 'product_image': widget.item.images.first,
          'product_price': widget.item.price,
          'product_currency': widget.item.currency,
        },
      );

      final convData = response.data['conversation'] as Map<String, dynamic>?;
      if (convData == null || !context.mounted) return;

      final convId = convData['id']?.toString() ?? convData['_id']?.toString() ?? '';
      if (convId.isEmpty) return;

      final conversation = SwaConversation(
        id: convId,
        participantId: widget.item.sellerId,
        participantName: widget.item.sellerName,
        lastMessage: '',
        createdAt: convData['created_at']?.toString() ?? DateTime.now().toIso8601String(),
        type: 'swa_market',
        context: convData,
        marketItemId: widget.item.itemId,
        marketItemTitle: widget.item.title,
        marketItemPrice: '${widget.item.price.toStringAsFixed(0)} ${widget.item.currency}',
        marketItemImage: widget.item.images.isNotEmpty ? widget.item.images.first : null,
      );

      messenger.hideCurrentSnackBar();
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SwaChatPage(conversation: conversation)),
        );
      }
    } catch (e) {
      messenger.hideCurrentSnackBar();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ouvrir la conversation: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accessAsync = ref.watch(swaAccessProvider);
    final isOwner = _currentUserId != null && (
      _currentUserId == widget.item.sellerId ||
      accessAsync.whenOrNull(data: (a) => a.canPublish) == true
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  // Galerie images scrollable avec indicateurs
                  if (widget.item.images.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 220,
                            child: PageView.builder(
                              controller: _pageCtrl,
                              itemCount: widget.item.images.length,
                              onPageChanged: (i) => setState(() => _currentIndex = i),
                              itemBuilder: (_, i) => Image.network(
                                SwaAppConfig.mediaUrl(widget.item.images[i]),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) => Container(
                                  color: SwaTheme.background,
                                  child: const Icon(Icons.storefront_outlined, size: 48),
                                ),
                              ),
                            ),
                          ),
                          // Indicateurs de pages — centre bas
                          if (widget.item.images.length > 1)
                            Positioned(
                              bottom: 10,
                              left: 0, right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(widget.item.images.length, (i) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  width: _currentIndex == i ? 14 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _currentIndex == i ? Colors.white : Colors.white54,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                )),
                              ),
                            ),
                          // Icône œil — bas gauche
                          Positioned(
                            bottom: 10,
                            left: 10,
                            child: GestureDetector(
                              onTap: () => SwaImageViewer.show(context, widget.item.images, initialIndex: _currentIndex),
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: Colors.black.withOpacity(0.55), shape: BoxShape.circle),
                                child: const Icon(Icons.visibility, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  // Titre + boutons owner (toujours visible)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(widget.item.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
                      ),
                      // Spinner tant que l'identité n'est pas chargée
                      if (_currentUserId == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      else if (isOwner) ...[  
                        IconButton(
                          icon: Icon(Icons.edit_outlined, color: SwaTheme.primary),
                          onPressed: () => _edit(context),
                          tooltip: 'Modifier',
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: SwaTheme.error),
                          onPressed: _deleting ? null : () => _delete(context),
                          tooltip: 'Supprimer',
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${widget.item.price.toStringAsFixed(0)} ${widget.item.currency}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: SwaTheme.primary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text(widget.item.city, style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                      const SizedBox(width: 16),
                      Icon(Icons.label_outline, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text(widget.item.condition == 'new' ? 'Neuf' : widget.item.condition == 'refurbished' ? 'Rénové' : 'Occasion',
                          style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text('Vendeur : ${widget.item.sellerName}', style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (!isOwner)
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _contactSellerViaChat(context),
                          icon: const Icon(Icons.chat_outlined),
                          tooltip: 'Contacter par chat',
                          style: IconButton.styleFrom(
                            backgroundColor: SwaTheme.primary.withOpacity(0.1),
                            foregroundColor: SwaTheme.primary,
                            padding: const EdgeInsets.all(14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (widget.item.phone.isNotEmpty)
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.phone_outlined),
                              label: Text('Contacter : ${widget.item.phone}'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SwaTheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  // Description expandable — après le bouton contacter
                  if (widget.item.description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Description', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: SwaTheme.textPrimary)),
                        const Spacer(),
                        if (widget.item.description.length > 150)
                          GestureDetector(
                            onTap: () => setState(() => _descExpanded = !_descExpanded),
                            child: Row(
                              children: [
                                Text(_descExpanded ? 'Voir moins' : 'Voir plus',
                                    style: TextStyle(fontSize: 12, color: SwaTheme.primary, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 2),
                                Icon(_descExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                    color: SwaTheme.primary, size: 18),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 200),
                      crossFadeState: _descExpanded || widget.item.description.length <= 150
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: Text(
                        widget.item.description.length > 150
                            ? '${widget.item.description.substring(0, 150)}...'
                            : widget.item.description,
                        style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.5),
                      ),
                      secondChild: Text(
                        widget.item.description,
                        style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Formulaire Modifier un article ──────────────────────────────────────────

class MarketEditItemSheet extends ConsumerStatefulWidget {
  final MarketItem item;
  const MarketEditItemSheet({super.key, required this.item});

  @override
  ConsumerState<MarketEditItemSheet> createState() => _EditItemSheetState();
}

class _EditItemSheetState extends ConsumerState<MarketEditItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _phoneCtrl;
  late String _category;
  late String _condition;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.title);
    _descCtrl = TextEditingController(text: widget.item.description);
    _priceCtrl = TextEditingController(text: widget.item.price.toStringAsFixed(0));
    _cityCtrl = TextEditingController(text: widget.item.city);
    _phoneCtrl = TextEditingController(text: widget.item.phone);
    _category = widget.item.category;
    _condition = widget.item.condition;
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    _cityCtrl.dispose(); _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final token = await TokenStorage().readAccessToken();
      final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/market/items/${widget.item.itemId}');
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'category': _category,
          'price': double.tryParse(_priceCtrl.text.trim()) ?? 0,
          'currency': 'XOF',
          'condition': _condition,
          'city': _cityCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'images': widget.item.images,
        }),
      );
      if (response.statusCode == 200) {
        ref.invalidate(_marketItemsProvider);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Article mis à jour !'), backgroundColor: SwaTheme.success),
          );
        }
      } else {
        throw Exception('Erreur (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 14),
                Text('Modifier l\'article', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
                const SizedBox(height: 16),
                TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Titre *', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Titre requis' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 3),
                const SizedBox(height: 12),
                TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Prix (XOF) *', border: OutlineInputBorder()), keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Prix requis' : null),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                  items: _categories.skip(1).map((c) => DropdownMenuItem(value: c['id'] as String, child: Text(c['label'] as String))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _condition,
                  decoration: const InputDecoration(labelText: 'État', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'new', child: Text('Neuf')),
                    DropdownMenuItem(value: 'used', child: Text('Occasion')),
                    DropdownMenuItem(value: 'refurbished', child: Text('Rénové')),
                  ],
                  onChanged: (v) => setState(() => _condition = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'Ville', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone contact', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Enregistrer les modifications', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Formulaire Vendre un article ─────────────────────────────────────────────

class MarketAddItemSheet extends ConsumerStatefulWidget {
  const MarketAddItemSheet({super.key});

  @override
  ConsumerState<MarketAddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends ConsumerState<MarketAddItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  
  String _category = 'furniture';
  String _condition = 'used';
  bool _loading = false;
  List<XFile> _selectedImages = [];
  List<Uint8List> _selectedImageBytes = [];

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    _cityCtrl.dispose(); _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        // Lire les bytes d'abord
        final List<Uint8List> bytesList = [];
        for (final image in images) {
          final bytes = await image.readAsBytes();
          bytesList.add(bytes);
        }
        
        // Ajouter les deux listes ensemble dans un seul setState
        setState(() {
          _selectedImages.addAll(images);
          _selectedImageBytes.addAll(bytesList);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sélection: $e'), backgroundColor: SwaTheme.error),
        );
      }
    }
  }

  MediaType _mimeFromFilename(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    const map = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg',
      'png': 'image/png', 'webp': 'image/webp',
      'gif': 'image/gif', 'bmp': 'image/bmp',
    };
    final mime = map[ext] ?? 'image/jpeg';
    final parts = mime.split('/');
    return MediaType(parts[0], parts[1]);
  }

  Future<String?> _uploadSingleImage(Uint8List bytes, String filename) async {
    // Garantir un token valide (rafraîchit si expiré)
    final token = await AuthTokenCoordinator.ensureFreshAccessToken();
    final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/upload');
    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(http.MultipartFile.fromBytes(
      'file', bytes,
      filename: filename,
      contentType: _mimeFromFilename(filename),
    ));
    print('[Market] Upload → $uri (token=${token != null ? 'oui' : 'NON'}) file=$filename');
    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    print('[Market] Upload status=${streamed.statusCode} body=$body');
    if (streamed.statusCode == 200) {
      final data = json.decode(body) as Map<String, dynamic>;
      return data['media_url'] as String?;
    }
    throw Exception('Upload échoué (${streamed.statusCode}): $body');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // 1. Upload des images
      final List<String> imageUrls = [];
      for (int i = 0; i < _selectedImages.length; i++) {
        final url = await _uploadSingleImage(_selectedImageBytes[i], _selectedImages[i].name);
        if (url != null) imageUrls.add(url);
      }
      print('[Market] Images uploadées: $imageUrls');

      // 2. Créer l'article (token frais garanti)
      final token = await AuthTokenCoordinator.ensureFreshAccessToken();
      final uri = Uri.parse('${SwaAppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '')}/swa/market/items');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'category': _category,
          'price': double.tryParse(_priceCtrl.text.trim()) ?? 0,
          'currency': 'XOF',
          'condition': _condition,
          'city': _cityCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'images': imageUrls,
        }),
      );
      print('[Market] Create item status=${response.statusCode} body=${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        ref.invalidate(_marketItemsProvider);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Article publié !'), backgroundColor: SwaTheme.success),
          );
        }
      } else {
        throw Exception('Erreur serveur (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      print('[Market] Erreur submit: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: SwaTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      _selectedImageBytes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 14),
                Text('Vendre un article', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
                const SizedBox(height: 16),
                
                // Section Images
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: SwaTheme.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.photo_library, color: SwaTheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Text('Images', style: TextStyle(fontWeight: FontWeight.w600, color: SwaTheme.textPrimary)),
                          const Spacer(),
                          Text('${_selectedImages.length} image${_selectedImages.length > 1 ? 's' : ''}', 
                            style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Bouton ajouter images
                      GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            color: SwaTheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: SwaTheme.border, style: BorderStyle.solid),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate, color: SwaTheme.textSecondary, size: 32),
                                const SizedBox(height: 8),
                                Text('Ajouter des images', style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Affichage des images sélectionnées
                      if (_selectedImages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedImages.length,
                            itemBuilder: (context, index) {
                              return Stack(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: SwaTheme.border),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.memory(
                                        _selectedImageBytes[index],
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: SwaTheme.surfaceVariant,
                                            child: Icon(
                                              Icons.broken_image,
                                              color: SwaTheme.textTertiary,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: SwaTheme.error,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, color: Colors.white, size: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Titre *', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Titre requis' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 3),
                const SizedBox(height: 12),
                TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Prix (XOF) *', border: OutlineInputBorder()), keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Prix requis' : null),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                  items: _categories.skip(1).map((c) => DropdownMenuItem(value: c['id'] as String, child: Text(c['label'] as String))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _condition,
                  decoration: const InputDecoration(labelText: 'État', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'new', child: Text('Neuf')),
                    DropdownMenuItem(value: 'used', child: Text('Occasion')),
                    DropdownMenuItem(value: 'refurbished', child: Text('Rénové')),
                  ],
                  onChanged: (v) => setState(() => _condition = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'Ville', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone contact', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: SwaTheme.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Publier l\'article', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

