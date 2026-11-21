// Pull-to-Refresh et Infinite Scroll SWA Premium
import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';
import '../animations/swa_animations.dart';

/// Pull-to-Refresh personnalisé avec animation premium
class SwaRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? backgroundColor;
  final Color? color;

  const SwaRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.backgroundColor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: onRefresh,
      backgroundColor: backgroundColor ?? (isDark ? SwaTheme.surfaceVariant : SwaTheme.surface),
      color: color ?? SwaTheme.primary,
      displacement: 80.0,
      strokeWidth: 2.5,
      triggerMode: RefreshIndicatorTriggerMode.anywhere,
      child: child,
    );
  }
}

/// Pull-to-Refresh avec animation personnalisée
class SwaCustomRefreshIndicator extends StatefulWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final Widget? customIndicator;

  const SwaCustomRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.customIndicator,
  });

  @override
  State<SwaCustomRefreshIndicator> createState() => _SwaCustomRefreshIndicatorState();
}

class _SwaCustomRefreshIndicatorState extends State<SwaCustomRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: SwaTheme.durationNormal,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await _controller.forward();
    await widget.onRefresh();
    await _controller.reverse();
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      backgroundColor: SwaTheme.surface,
      color: SwaTheme.primary,
      child: widget.child,
    );
  }
}

/// Infinite Scroll avec chargement intelligent
class SwaInfiniteScroll<T> extends StatefulWidget {
  final List<T> items;
  final Future<List<T>> Function() onLoadMore;
  final bool hasMore;
  final bool isLoading;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final Widget? errorWidget;
  final VoidCallback? onRetry;
  final EdgeInsets? padding;
  final double? itemExtent;

  const SwaInfiniteScroll({
    super.key,
    required this.items,
    required this.onLoadMore,
    required this.hasMore,
    required this.isLoading,
    required this.itemBuilder,
    this.loadingWidget,
    this.emptyWidget,
    this.errorWidget,
    this.onRetry,
    this.padding,
    this.itemExtent,
  });

  @override
  State<SwaInfiniteScroll<T>> createState() => _SwaInfiniteScrollState<T>();
}

class _SwaInfiniteScrollState<T> extends State<SwaInfiniteScroll<T>> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_isLoadingMore || !widget.hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final delta = maxScroll - currentScroll;

    if (delta < 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);

    try {
      await widget.onLoadMore();
    } catch (e) {
      // Error handling
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty && !widget.isLoading) {
      return widget.emptyWidget ?? const SizedBox.shrink();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      itemExtent: widget.itemExtent,
      itemCount: widget.items.length + (widget.hasMore || _isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < widget.items.length) {
          return widget.itemBuilder(context, widget.items[index], index);
        }

        // Loading indicator at the bottom
        if (widget.isLoading || _isLoadingMore) {
          return widget.loadingWidget ??
              Padding(
                padding: const EdgeInsets.all(SwaTheme.spacingLg),
                child: Center(
                  child: SwaAnimations.rotate(
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(SwaTheme.primary),
                      ),
                    ),
                  ),
                ),
              );
        }

        // End of list indicator
        if (!widget.hasMore) {
          return Padding(
            padding: const EdgeInsets.all(SwaTheme.spacingLg),
            child: Center(
              child: Text(
                'Fin de la liste',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SwaTheme.textTertiary,
                ),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// Infinite Scroll pour GridView
class SwaInfiniteGrid<T> extends StatefulWidget {
  final List<T> items;
  final Future<List<T>> Function() onLoadMore;
  final bool hasMore;
  final bool isLoading;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final SliverGridDelegate gridDelegate;
  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final EdgeInsets? padding;

  const SwaInfiniteGrid({
    super.key,
    required this.items,
    required this.onLoadMore,
    required this.hasMore,
    required this.isLoading,
    required this.itemBuilder,
    required this.gridDelegate,
    this.loadingWidget,
    this.emptyWidget,
    this.padding,
  });

  @override
  State<SwaInfiniteGrid<T>> createState() => _SwaInfiniteGridState<T>();
}

class _SwaInfiniteGridState<T> extends State<SwaInfiniteGrid<T>> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_isLoadingMore || !widget.hasMore) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final delta = maxScroll - currentScroll;

    if (delta < 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);

    try {
      await widget.onLoadMore();
    } catch (e) {
      // Error handling
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty && !widget.isLoading) {
      return widget.emptyWidget ?? const SizedBox.shrink();
    }

    return GridView.builder(
      controller: _scrollController,
      padding: widget.padding,
      gridDelegate: widget.gridDelegate,
      itemCount: widget.items.length + (widget.hasMore || _isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < widget.items.length) {
          return widget.itemBuilder(context, widget.items[index], index);
        }

        // Loading indicator
        if (widget.isLoading || _isLoadingMore) {
          return widget.loadingWidget ??
              Center(
                child: SwaAnimations.rotate(
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(SwaTheme.primary),
                  ),
                ),
              );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

/// Widget de chargement pour infinite scroll
class SwaLoadingMoreIndicator extends StatelessWidget {
  final String? message;

  const SwaLoadingMoreIndicator({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: SwaTheme.spacingLg,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SwaAnimations.rotate(
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(SwaTheme.primary),
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: SwaTheme.spacingSm),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SwaTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Indicateur de fin de liste
class SwaEndOfListIndicator extends StatelessWidget {
  final String? message;

  const SwaEndOfListIndicator({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: SwaTheme.spacingLg,
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                height: 1,
                color: SwaTheme.border,
                margin: const EdgeInsets.symmetric(horizontal: SwaTheme.spacingMd),
              ),
            ),
            Text(
              message ?? 'Fin de la liste',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SwaTheme.textTertiary,
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                color: SwaTheme.border,
                margin: const EdgeInsets.symmetric(horizontal: SwaTheme.spacingMd),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wrapper combinant RefreshIndicator et InfiniteScroll
class SwaRefreshableInfiniteList<T> extends StatelessWidget {
  final List<T> items;
  final Future<void> Function() onRefresh;
  final Future<List<T>> Function() onLoadMore;
  final bool hasMore;
  final bool isLoading;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final EdgeInsets? padding;
  final double? itemExtent;
  final ScrollController? scrollController;

  const SwaRefreshableInfiniteList({
    super.key,
    required this.items,
    required this.onRefresh,
    required this.onLoadMore,
    required this.hasMore,
    required this.isLoading,
    required this.itemBuilder,
    this.loadingWidget,
    this.emptyWidget,
    this.padding,
    this.itemExtent,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return SwaRefreshIndicator(
      onRefresh: onRefresh,
      child: SwaInfiniteScroll<T>(
        items: items,
        onLoadMore: onLoadMore,
        hasMore: hasMore,
        isLoading: isLoading,
        itemBuilder: itemBuilder,
        loadingWidget: loadingWidget,
        emptyWidget: emptyWidget,
        padding: padding,
        itemExtent: itemExtent,
      ),
    );
  }
}
