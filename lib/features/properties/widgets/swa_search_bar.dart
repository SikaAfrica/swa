// Widget de barre de recherche SWA
import 'package:flutter/material.dart';
import '../../../core/theme/swa_theme.dart';

class SwaSearchBar extends StatefulWidget {
  final String hintText;
  final Function(String) onSearch;
  final VoidCallback? onClear;
  final TextEditingController? controller;

  const SwaSearchBar({
    super.key,
    required this.hintText,
    required this.onSearch,
    this.onClear,
    this.controller,
  });

  @override
  State<SwaSearchBar> createState() => _SwaSearchBarState();
}

class _SwaSearchBarState extends State<SwaSearchBar> {
  late TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _controller.text.isNotEmpty;
    });
  }

  void _onSearch() {
    if (_controller.text.isNotEmpty) {
      widget.onSearch(_controller.text);
    }
  }

  void _onClear() {
    _controller.clear();
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        border: Border.all(color: SwaTheme.border),
        boxShadow: SwaTheme.cardShadow,
      ),
      child: TextField(
        controller: _controller,
        onSubmitted: (_) => _onSearch(),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: SwaTheme.textTertiary,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: SwaTheme.textSecondary,
            size: 20,
          ),
          suffixIcon: _hasText
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: SwaTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: _onClear,
                )
              : IconButton(
                  icon: Icon(
                    Icons.tune,
                    color: SwaTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: () {
                    // TODO: Ouvrir les filtres
                  },
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        style: TextStyle(
          color: SwaTheme.textPrimary,
          fontSize: 14,
        ),
      ),
    );
  }
}
