// Page Market SWA — Marketplace matériaux, meubles et équipements maison
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/providers/swa_providers.dart';
import '../../../core/widgets/swa_app_bar.dart';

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

final _marketItemsProvider = FutureProvider.family<List<MarketItem>, String>((ref, category) async {
  final dio = ref.watch(dioProvider);
  try {
    final params = <String, dynamic>{};
    if (category != 'all') params['category'] = category;
    final response = await dio.get('/swa/market/items', queryParameters: params);
    final data = response.data as Map<String, dynamic>;
    final items = data['items'] as List? ?? [];
    return items.map((e) => MarketItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  } catch (_) {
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
    final itemsAsync = ref.watch(_marketItemsProvider(_category));

    return Scaffold(
      backgroundColor: SwaTheme.background,
      appBar: SwaAppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: SwaTheme.primary),
            tooltip: 'Vendre un article',
            onPressed: () => _showAddItemSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryBar(),
          _buildStatsBar(itemsAsync),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _buildError(() => ref.invalidate(_marketItemsProvider(_category))),
              data: (items) => items.isEmpty
                  ? _buildEmpty()
                  : RefreshIndicator(
                      onRefresh: () async => ref.invalidate(_marketItemsProvider(_category)),
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) => _MarketCard(item: items[index]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MarketAddItemSheet(),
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

  Widget _buildStatsBar(AsyncValue<List<MarketItem>> itemsAsync) {
    final count = itemsAsync.whenOrNull(data: (l) => l.length) ?? 0;
    return Container(
      color: SwaTheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Text(
            '$count article${count > 1 ? 's' : ''} disponible${count > 1 ? 's' : ''}',
            style: TextStyle(fontSize: 12, color: SwaTheme.textSecondary),
          ),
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
                        ? Image.network(item.images.first, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder())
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

class _ItemDetailSheet extends StatelessWidget {
  final MarketItem item;
  const _ItemDetailSheet({required this.item});

  @override
  Widget build(BuildContext context) {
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
                  if (item.images.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 200,
                        child: Image.network(item.images.first, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: SwaTheme.background, child: const Icon(Icons.storefront_outlined, size: 48))),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(item.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
                  const SizedBox(height: 6),
                  Text('${item.price.toStringAsFixed(0)} ${item.currency}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: SwaTheme.primary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text(item.city, style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                      const SizedBox(width: 16),
                      Icon(Icons.label_outline, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text(item.condition == 'new' ? 'Neuf' : item.condition == 'refurbished' ? 'Rénové' : 'Occasion',
                          style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text('Description', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: SwaTheme.textPrimary)),
                  const SizedBox(height: 6),
                  Text(item.description.isEmpty ? 'Aucune description fournie.' : item.description,
                      style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary, height: 1.5)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 14, color: SwaTheme.textTertiary),
                      const SizedBox(width: 4),
                      Text('Vendeur : ${item.sellerName}', style: TextStyle(fontSize: 13, color: SwaTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (item.phone.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.phone_outlined),
                        label: Text('Contacter : ${item.phone}'),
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
            ),
          ],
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
  String _category = 'furniture';
  String _condition = 'used';
  bool _loading = false;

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
      final dio = ref.read(dioProvider);
      await dio.post('/swa/market/items', data: {
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'category': _category,
        'price': double.tryParse(_priceCtrl.text.trim()) ?? 0,
        'currency': 'XOF',
        'condition': _condition,
        'city': _cityCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'images': [],
      });
      ref.invalidate(_marketItemsProvider);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('Article publié !'), backgroundColor: SwaTheme.success),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: SwaTheme.error),
      );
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
                Text('Vendre un article', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: SwaTheme.textPrimary)),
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
