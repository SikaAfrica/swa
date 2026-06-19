// Propriétés en vedette – design professionnel, clic → espace SWA avec bien mis en avant
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/swa_theme.dart';
import '../../../space/presentation/widgets/visite_en_ligne_sheet.dart';

class FeaturedProperties extends StatelessWidget {
  const FeaturedProperties({super.key});

  static const String _defaultAgentId = 'swa-default';

  @override
  Widget build(BuildContext context) {
    final properties = [
      {'id': 'p1', 'agentId': _defaultAgentId, 'name': 'Villa moderne 4 chambres', 'price': '45 000 000', 'location': 'Cocody, Abidjan', 'type': 'Villa', 'status': 'À vendre', 'area': 150, 'beds': 4, 'baths': 2},
      {'id': 'p2', 'agentId': _defaultAgentId, 'name': 'Appartement 3 pièces', 'price': '25 000 000', 'location': 'Plateau, Abidjan', 'type': 'Appartement', 'status': 'À louer', 'area': 85, 'beds': 3, 'baths': 1},
      {'id': 'p3', 'agentId': _defaultAgentId, 'name': 'Studio meublé', 'price': '8 000 000', 'location': 'Marcory, Abidjan', 'type': 'Studio', 'status': 'À vendre', 'area': 35, 'beds': 1, 'baths': 1},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Propriétés en vedette',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SwaTheme.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/properties'),
                child: Text(
                  'Voir tout',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SwaTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 340,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: properties.length,
            itemBuilder: (context, index) {
              final p = properties[index];
              return _PropertyCard(
                id: p['id'].toString(),
                agentId: p['agentId'].toString(),
                name: p['name'].toString(),
                price: p['price'].toString(),
                location: p['location'].toString(),
                type: p['type'].toString(),
                status: p['status'].toString(),
                area: p['area'] as int,
                beds: p['beds'] as int,
                baths: p['baths'] as int,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Section « Propriétés récentes » – même design et logique (clic → espace, visite en ligne).
class RecentProperties extends StatelessWidget {
  const RecentProperties({super.key});

  static const String _defaultAgentId = 'swa-default';

  @override
  Widget build(BuildContext context) {
    final properties = [
      {'id': 'r1', 'agentId': _defaultAgentId, 'name': 'Villa avec piscine', 'price': '65 000 000', 'location': 'Riviera, Abidjan', 'type': 'Villa', 'status': 'À vendre', 'area': 220, 'beds': 5, 'baths': 3},
      {'id': 'r2', 'agentId': _defaultAgentId, 'name': 'Duplex Plateau', 'price': '38 000 000', 'location': 'Plateau, Abidjan', 'type': 'Appartement', 'status': 'À louer', 'area': 120, 'beds': 4, 'baths': 2},
      {'id': 'r3', 'agentId': _defaultAgentId, 'name': 'Studio proche mer', 'price': '12 000 000', 'location': 'Bassam', 'type': 'Studio', 'status': 'À vendre', 'area': 42, 'beds': 1, 'baths': 1},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Propriétés récentes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SwaTheme.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/properties'),
                child: Text(
                  'Voir tout',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SwaTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 340,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: properties.length,
            itemBuilder: (context, index) {
              final p = properties[index];
              return _PropertyCard(
                id: p['id'].toString(),
                agentId: p['agentId'].toString(),
                name: p['name'].toString(),
                price: p['price'].toString(),
                location: p['location'].toString(),
                type: p['type'].toString(),
                status: p['status'].toString(),
                area: p['area'] as int,
                beds: p['beds'] as int,
                baths: p['baths'] as int,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  final String id;
  final String agentId;
  final String name;
  final String price;
  final String location;
  final String type;
  final String status;
  final int area;
  final int beds;
  final int baths;

  const _PropertyCard({
    required this.id,
    required this.agentId,
    required this.name,
    required this.price,
    required this.location,
    required this.type,
    required this.status,
    required this.area,
    required this.beds,
    required this.baths,
  });

  @override
  Widget build(BuildContext context) {
    final isVente = status == 'À vendre';
    final accentColor = isVente ? SwaTheme.success : SwaTheme.info;

    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/space/$agentId?propertyId=$id'),
          borderRadius: BorderRadius.circular(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bande d'accent verticale (statut)
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Bloc hero : fond + dégradé + titre & prix en overlay
                      Stack(
                        children: [
                          Container(
                            height: 130,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  SwaTheme.surfaceVariant,
                                  SwaTheme.background,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                type == 'Villa' ? Icons.villa_rounded : type == 'Appartement' ? Icons.apartment_rounded : Icons.home_work_rounded,
                                size: 48,
                                color: SwaTheme.textTertiary.withOpacity(0.6),
                              ),
                            ),
                          ),
                          // Dégradé bas pour lisibilité du texte
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            right: 40,
                            bottom: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$price FCFA',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Material(
                              color: Colors.white.withOpacity(0.9),
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: () {},
                                customBorder: const CircleBorder(),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(Icons.favorite_border, size: 20, color: SwaTheme.textSecondary),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 1))],
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Contenu : chips + lieu + actions
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _SpecChip(icon: Icons.square_foot_rounded, label: '${area}m²'),
                                _SpecChip(icon: Icons.bed_rounded, label: '$beds ch.'),
                                _SpecChip(icon: Icons.bathroom_rounded, label: '$baths sdb'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.place_rounded, size: 14, color: SwaTheme.textTertiary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(fontSize: 12, color: SwaTheme.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => showVisiteEnLigneSheet(context, propertyId: id, agentId: agentId),
                                  icon: const Icon(Icons.videocam_outlined, size: 18),
                                  label: const Text('Visite en ligne'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: SwaTheme.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => context.go('/space/$agentId?propertyId=$id'),
                                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                                    label: const Text('Voir'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: SwaTheme.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _SpecChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SpecChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SwaTheme.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: SwaTheme.textTertiary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: SwaTheme.textSecondary)),
        ],
      ),
    );
  }
}
