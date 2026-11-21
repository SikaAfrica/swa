// Widget barre de recherche SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';

class SwaSearchBar extends StatefulWidget {
  final Function(String) onSearch;
  final VoidCallback onFilterTap;
  final String? hintText;
  final bool showFilterButton;

  const SwaSearchBar({
    super.key,
    required this.onSearch,
    required this.onFilterTap,
    this.hintText,
    this.showFilterButton = true,
  });

  @override
  State<SwaSearchBar> createState() => _SwaSearchBarState();
}

class _SwaSearchBarState extends State<SwaSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      widget.onSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: widget.hintText ?? 'Rechercher une propriété...',
                hintStyle: TextStyle(color: SwaTheme.textTertiary),
                prefixIcon: Icon(
                  Icons.search,
                  color: SwaTheme.textSecondary,
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: SwaTheme.textSecondary,
                        ),
                        onPressed: () {
                          _controller.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
              onSubmitted: (_) => _handleSearch(),
              textInputAction: TextInputAction.search,
            ),
          ),
          if (widget.showFilterButton) ...[
            Container(
              height: 40,
              width: 1,
              color: SwaTheme.border,
            ),
            IconButton(
              icon: Icon(
                Icons.tune,
                color: SwaTheme.textSecondary,
              ),
              onPressed: widget.onFilterTap,
            ),
          ],
        ],
      ),
    );
  }
}

// Widget de recherche avancée
class SwaAdvancedSearchBar extends StatefulWidget {
  final Function(String) onSearch;
  final VoidCallback onFilterTap;
  final String? initialQuery;
  final Function(String)? onQuickFilterTap;

  const SwaAdvancedSearchBar({
    super.key,
    required this.onSearch,
    required this.onFilterTap,
    this.initialQuery,
    this.onQuickFilterTap,
  });

  @override
  State<SwaAdvancedSearchBar> createState() => _SwaAdvancedSearchBarState();
}

class _SwaAdvancedSearchBarState extends State<SwaAdvancedSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _controller.text = widget.initialQuery!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final query = _controller.text.trim();
    widget.onSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        boxShadow: SwaTheme.cardShadow,
      ),
      child: Column(
        children: [
          // Barre de recherche principale
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Rechercher une propriété...',
              hintStyle: TextStyle(color: SwaTheme.textTertiary),
              prefixIcon: Icon(
                Icons.search,
                color: SwaTheme.textSecondary,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_controller.text.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: SwaTheme.textSecondary,
                      ),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                    ),
                  IconButton(
                    icon: Icon(
                      Icons.tune,
                      color: SwaTheme.textSecondary,
                    ),
                    onPressed: widget.onFilterTap,
                  ),
                ],
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              setState(() {});
            },
            onSubmitted: (_) => _handleSearch(),
            textInputAction: TextInputAction.search,
          ),
          
          // Filtres rapides
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: SwaTheme.surfaceVariant,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildQuickFilter('Appartement', Icons.apartment),
                        const SizedBox(width: 8),
                        _buildQuickFilter('Villa', Icons.home),
                        const SizedBox(width: 8),
                        _buildQuickFilter('Studio', Icons.room),
                        const SizedBox(width: 8),
                        _buildQuickFilter('Commercial', Icons.business),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.filter_list,
                    color: SwaTheme.primary,
                  ),
                  onPressed: widget.onFilterTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilter(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        widget.onQuickFilterTap?.call(label);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: SwaTheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: SwaTheme.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: SwaTheme.primary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: SwaTheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
