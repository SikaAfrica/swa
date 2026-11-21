// Skeleton Loaders SWA Premium - État de chargement élégant
import 'package:flutter/material.dart';
import '../theme/swa_theme.dart';
import '../animations/swa_animations.dart';

/// Skeleton Card pour propriétés
class SwaPropertyCardSkeleton extends StatelessWidget {
  final bool isCompact;
  final bool showActions;

  const SwaPropertyCardSkeleton({
    super.key,
    this.isCompact = false,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SwaTheme.surface,
        borderRadius: SwaTheme.borderRadius,
        border: Border.all(color: SwaTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          Expanded(
            flex: isCompact ? 2 : 3,
            child: Container(
              decoration: BoxDecoration(
                color: SwaTheme.surfaceVariant,
                borderRadius: BorderRadius.vertical(
                  top: SwaTheme.borderRadius.radius,
                ),
              ),
              child: SwaAnimations.shimmer(
                child: Container(
                  color: SwaTheme.border,
                ),
              ),
            ),
          ),
          // Content skeleton
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(SwaTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Price skeleton
                  Container(
                    height: 20,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: SwaTheme.surfaceVariant,
                      borderRadius: SwaTheme.borderRadiusSmall,
                    ),
                    child: SwaAnimations.shimmer(
                      child: Container(color: SwaTheme.border),
                    ),
                  ),
                  const SizedBox(height: SwaTheme.spacingSm),
                  // Title skeleton
                  Container(
                    height: 16,
                    width: isCompact ? double.infinity : 200,
                    decoration: BoxDecoration(
                      color: SwaTheme.surfaceVariant,
                      borderRadius: SwaTheme.borderRadiusSmall,
                    ),
                    child: SwaAnimations.shimmer(
                      child: Container(color: SwaTheme.border),
                    ),
                  ),
                  const SizedBox(height: SwaTheme.spacingXs),
                  // Location skeleton
                  if (!isCompact)
                    Container(
                      height: 14,
                      width: 150,
                      decoration: BoxDecoration(
                        color: SwaTheme.surfaceVariant,
                        borderRadius: SwaTheme.borderRadiusSmall,
                      ),
                      child: SwaAnimations.shimmer(
                        child: Container(color: SwaTheme.border),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton pour liste horizontale
class SwaHorizontalListSkeleton extends StatelessWidget {
  final int itemCount;
  final double itemWidth;
  final double itemHeight;

  const SwaHorizontalListSkeleton({
    super.key,
    this.itemCount = 3,
    this.itemWidth = 280,
    this.itemHeight = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: SwaTheme.spacingMd),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: SwaTheme.spacingMd),
            child: SizedBox(
              width: itemWidth,
              child: const SwaPropertyCardSkeleton(),
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton pour grille
class SwaGridSkeleton extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;

  const SwaGridSkeleton({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.85,
        crossAxisSpacing: SwaTheme.spacingMd,
        mainAxisSpacing: SwaTheme.spacingMd,
      ),
      padding: const EdgeInsets.all(SwaTheme.spacingMd),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return const SwaPropertyCardSkeleton(isCompact: true, showActions: false);
      },
    );
  }
}

/// Skeleton pour avatar
class SwaAvatarSkeleton extends StatelessWidget {
  final double size;

  const SwaAvatarSkeleton({
    super.key,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        shape: BoxShape.circle,
      ),
      child: SwaAnimations.shimmer(
        child: Container(
          decoration: BoxDecoration(
            color: SwaTheme.border,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Skeleton pour texte
class SwaTextSkeleton extends StatelessWidget {
  final double width;
  final double height;
  final int lines;

  const SwaTextSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.lines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        lines,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index < lines - 1 ? SwaTheme.spacingXs : 0,
          ),
          child: Container(
            height: height,
            width: index == lines - 1 && lines > 1 ? width * 0.7 : width,
            decoration: BoxDecoration(
              color: SwaTheme.surfaceVariant,
              borderRadius: SwaTheme.borderRadiusSmall,
            ),
            child: SwaAnimations.shimmer(
              child: Container(color: SwaTheme.border),
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton pour bouton
class SwaButtonSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const SwaButtonSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: SwaTheme.borderRadiusMedium,
      ),
      child: SwaAnimations.shimmer(
        child: Container(color: SwaTheme.border),
      ),
    );
  }
}

/// Skeleton pour chip
class SwaChipSkeleton extends StatelessWidget {
  final double width;

  const SwaChipSkeleton({
    super.key,
    this.width = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 32,
      decoration: BoxDecoration(
        color: SwaTheme.surfaceVariant,
        borderRadius: SwaTheme.borderRadiusFull,
      ),
      child: SwaAnimations.shimmer(
        child: Container(color: SwaTheme.border),
      ),
    );
  }
}

/// Skeleton pour liste d'items
class SwaListItemSkeleton extends StatelessWidget {
  final bool showLeading;
  final bool showTrailing;

  const SwaListItemSkeleton({
    super.key,
    this.showLeading = true,
    this.showTrailing = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SwaTheme.spacingMd,
        vertical: SwaTheme.spacingSm,
      ),
      child: Row(
        children: [
          if (showLeading) ...[
            const SwaAvatarSkeleton(size: 40),
            const SizedBox(width: SwaTheme.spacingMd),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwaTextSkeleton(height: 16, lines: 1),
                const SizedBox(height: SwaTheme.spacingXs),
                SwaTextSkeleton(height: 14, width: 150, lines: 1),
              ],
            ),
          ),
          if (showTrailing) ...[
            const SizedBox(width: SwaTheme.spacingMd),
            SwaTextSkeleton(width: 60, height: 14, lines: 1),
          ],
        ],
      ),
    );
  }
}

/// Skeleton pour page complète
class SwaPageSkeleton extends StatelessWidget {
  final bool showAppBar;
  final bool showBottomNav;

  const SwaPageSkeleton({
    super.key,
    this.showAppBar = true,
    this.showBottomNav = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showAppBar)
          Container(
            height: 64,
            padding: const EdgeInsets.all(SwaTheme.spacingMd),
            decoration: BoxDecoration(
              color: SwaTheme.surface,
              border: Border(bottom: BorderSide(color: SwaTheme.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: SwaTheme.surfaceVariant,
                    borderRadius: SwaTheme.borderRadiusSmall,
                  ),
                  child: SwaAnimations.shimmer(
                    child: Container(color: SwaTheme.border),
                  ),
                ),
                const SizedBox(width: SwaTheme.spacingMd),
                Expanded(
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      color: SwaTheme.surfaceVariant,
                      borderRadius: SwaTheme.borderRadiusSmall,
                    ),
                    child: SwaAnimations.shimmer(
                      child: Container(color: SwaTheme.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SwaTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero skeleton
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: SwaTheme.surfaceVariant,
                    borderRadius: SwaTheme.borderRadiusLarge,
                  ),
                  child: SwaAnimations.shimmer(
                    child: Container(color: SwaTheme.border),
                  ),
                ),
                const SizedBox(height: SwaTheme.spacingLg),
                // Title skeleton
                SwaTextSkeleton(height: 24, lines: 2),
                const SizedBox(height: SwaTheme.spacingMd),
                // Content skeletons
                ...List.generate(4, (index) => const SwaListItemSkeleton()),
              ],
            ),
          ),
        ),
        if (showBottomNav)
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: SwaTheme.surface,
              border: Border(top: BorderSide(color: SwaTheme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                3,
                (index) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: SwaTheme.surfaceVariant,
                        borderRadius: SwaTheme.borderRadiusSmall,
                      ),
                      child: SwaAnimations.shimmer(
                        child: Container(color: SwaTheme.border),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 40,
                      height: 8,
                      decoration: BoxDecoration(
                        color: SwaTheme.surfaceVariant,
                        borderRadius: SwaTheme.borderRadiusSmall,
                      ),
                      child: SwaAnimations.shimmer(
                        child: Container(color: SwaTheme.border),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Wrapper pour afficher skeleton ou contenu
class SwaSkeletonWrapper extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final Widget? skeleton;

  const SwaSkeletonWrapper({
    super.key,
    required this.isLoading,
    required this.child,
    this.skeleton,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return skeleton ?? const SwaPageSkeleton();
    }
    return child;
  }
}
