// Navigation bottom pour SWA
import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';

class SwaBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback? onPlusPress;
  final VoidCallback? onNotificationPress;
  final VoidCallback? onSearchPress;
  final VoidCallback? onPublishPress;
  final int unreadCount;
  
  const SwaBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onPlusPress,
    this.onNotificationPress,
    this.onSearchPress,
    this.onPublishPress,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        border: Border(
          top: BorderSide(
            color: SwaTheme.border,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _buildNotificationButton(context),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: _buildLogoNavItem(index: 0),
                    ),
                    Expanded(
                      child: currentIndex == 2
                          ? _buildPublishButton(context)
                          : _buildNavItem(
                              icon: Icons.calendar_today_outlined,
                              activeIcon: Icons.calendar_today,
                              label: 'Visites',
                              index: 1,
                            ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.storefront_outlined,
                        activeIcon: Icons.storefront,
                        label: 'Market',
                        index: 2,
                      ),
                    ),
                  ],
                ),
              ),
              _buildPlusButton(context),
            ],
          ),
        )
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return GestureDetector(
      onTap: onNotificationPress,
      child: SizedBox(
        width: 56,
        height: 70,
        child: Stack(
          children: [
            Center(
              child: Icon(
                Icons.notifications_outlined,
                size: 22,
                color: SwaTheme.textSecondary,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: SwaTheme.error,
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

  Widget _buildPlusButton(BuildContext context) {
    final isMarket = currentIndex == 2;
    return GestureDetector(
      onTap: onPlusPress,
      child: SizedBox(
        width: 56,
        height: 70,
        child: Center(
          child: Icon(
            isMarket ? Icons.tune_outlined : Icons.add_circle_outline,
            size: 24,
            color: SwaTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchButton(BuildContext context) {
    return GestureDetector(
      onTap: onSearchPress,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, color: SwaTheme.textSecondary, size: 26),
          const SizedBox(height: 2),
          Text(
            'Recherche',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: SwaTheme.textSecondary, height: 1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishButton(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPublishPress,
      child: Container(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: SwaTheme.primary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add_circle_outline, color: SwaTheme.primary, size: 22),
          ),
          const SizedBox(height: 2),
          Text(
            'Publier',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: SwaTheme.primary,
            ),
          ),
        ],
        ),
      ),
    );
  }

  void _showSearchSheet(BuildContext context) {
    final isVisits = currentIndex == 1;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SwaSearchSheet(isVisits: isVisits),
    );
  }

  Widget _buildLogoNavItem({required int index}) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Container(
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? SwaTheme.primary.withOpacity(0.1) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                isSelected ? Icons.home_rounded : Icons.home_outlined,
                color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary,
                size: 26,
              ),
              const SizedBox(height: 2),
              Text(
                'Accueil',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: Container(
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? SwaTheme.primary.withOpacity(0.1) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isSelected ? activeIcon : icon,
                  key: ValueKey(isSelected),
                  color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? SwaTheme.primary : SwaTheme.textSecondary,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwaSearchSheet extends StatefulWidget {
  final bool isVisits;
  const _SwaSearchSheet({required this.isVisits});

  @override
  State<_SwaSearchSheet> createState() => _SwaSearchSheetState();
}

class _SwaSearchSheetState extends State<_SwaSearchSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSubmit(String value) {
    if (value.trim().isEmpty) return;
    Navigator.of(context).pop();
    if (widget.isVisits) {
      Navigator.of(context).pushNamed('/visits', arguments: value.trim());
    } else {
      Navigator.of(context).pushNamed('/search', arguments: value.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.isVisits ? 'Rechercher une visite...' : 'Rechercher une propriété...';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36, height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
                Text(
                  widget.isVisits ? 'Rechercher une visite' : 'Rechercher une propriété',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _onSubmit,
                  decoration: InputDecoration(
                    hintText: hint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 18),
                      onPressed: () => _onSubmit(_controller.text),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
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