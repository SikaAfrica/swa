// Wrapper de navigation pour SWA avec navigation horizontale et bottom
import 'package:flutter/material.dart';
import 'swa_horizontal_navigation.dart';
import 'swa_bottom_navigation.dart';

class SwaNavigationWrapper extends StatefulWidget {
  final Widget child;
  final String currentSpace;
  final int currentIndex;
  final Function(String) onSpaceChanged;
  final Function(int) onBottomNavChanged;
  
  const SwaNavigationWrapper({
    super.key,
    required this.child,
    required this.currentSpace,
    required this.currentIndex,
    required this.onSpaceChanged,
    required this.onBottomNavChanged,
  });

  @override
  State<SwaNavigationWrapper> createState() => _SwaNavigationWrapperState();
}

class _SwaNavigationWrapperState extends State<SwaNavigationWrapper> {
  late ScrollController _scrollController;
  bool _showHorizontalNav = true;
  double _lastScrollPosition = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    
    final currentPosition = _scrollController.offset;
    final isScrollingDown = currentPosition > _lastScrollPosition;
    
    // Masquer la navigation horizontale lors du scroll vers le bas
    if (isScrollingDown && currentPosition > 100) {
      if (_showHorizontalNav) {
        setState(() {
          _showHorizontalNav = false;
        });
      }
    } else if (!isScrollingDown || currentPosition < 50) {
      if (!_showHorizontalNav) {
        setState(() {
          _showHorizontalNav = true;
        });
      }
    }
    
    _lastScrollPosition = currentPosition;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Navigation horizontale (scrollable)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _showHorizontalNav ? 80 : 0,
            child: _showHorizontalNav
                ? SwaHorizontalNavigation(
                    currentSpace: widget.currentSpace,
                    onSpaceSelected: widget.onSpaceChanged,
                  )
                : const SizedBox.shrink(),
          ),
          
          // Contenu principal avec scroll
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification) {
                  _onScroll();
                }
                return false;
              },
              child: widget.child,
            ),
          ),
        ],
      ),
      
      // Navigation bottom
      bottomNavigationBar: SwaBottomNavigation(
        currentIndex: widget.currentIndex,
        onTap: widget.onBottomNavChanged,
      ),
    );
  }
}
