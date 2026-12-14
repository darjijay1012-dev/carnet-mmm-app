import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

enum HhPlaceholderVariant { defaultPattern, cream, navy }

/// A product photo in its tile, with optional corner slots for badges and
/// buttons. Falls back to a quiet branded tile when there is no image or the
/// image fails, so a missing photo never leaves a hole in a grid.
class HhProductPlaceholder extends StatelessWidget {
  final String label;
  final HhPlaceholderVariant variant;
  final String? imageUrl;
  final String? assetPath;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double? aspectRatio;
  final EdgeInsets margin;
  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;
  final Widget? bottomRight;
  final Widget? overlay;
  final double labelFontSize;
  final BoxFit fit;

  /// Inset of the corner slots from the tile edge.
  final double slotInset;

  const HhProductPlaceholder({
    super.key,
    required this.label,
    this.variant = HhPlaceholderVariant.defaultPattern,
    this.imageUrl,
    this.assetPath,
    this.width,
    this.height,
    this.borderRadius,
    this.aspectRatio,
    this.margin = EdgeInsets.zero,
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
    this.overlay,
    this.labelFontSize = 9,
    this.fit = BoxFit.cover,
    this.slotInset = AppSpacing.sm,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.lg);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (assetPath != null)
            Image.asset(
              assetPath!,
              fit: fit,
              errorBuilder: (_, __, ___) => _fallback(),
            )
          else if (imageUrl != null && imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: fit,
              fadeInDuration: AppMotion.base,
              fadeInCurve: AppMotion.emphasized,
              placeholder: (_, __) => _PatternBg(variant: variant, shimmer: true),
              errorWidget: (_, __, ___) => _fallback(),
            )
          else
            _fallback(),
          if (overlay != null) overlay!,
          if (topLeft != null)
            Positioned(top: slotInset, left: slotInset, child: topLeft!),
          if (topRight != null)
            Positioned(top: slotInset, right: slotInset, child: topRight!),
          if (bottomLeft != null)
            Positioned(bottom: slotInset, left: slotInset, child: bottomLeft!),
          if (bottomRight != null)
            Positioned(bottom: slotInset, right: slotInset, child: bottomRight!),
        ],
      ),
    );

    if (aspectRatio != null) {
      content = AspectRatio(aspectRatio: aspectRatio!, child: content);
    } else if (width != null || height != null) {
      content = SizedBox(width: width, height: height, child: content);
    }

    return Semantics(
      label: label,
      image: true,
      child: margin == EdgeInsets.zero
          ? content
          : Padding(padding: margin, child: content),
    );
  }

  Widget _fallback() => Stack(
        fit: StackFit.expand,
        children: [
          _PatternBg(variant: variant),
          Center(
            child: LayoutBuilder(
              builder: (_, c) {
                final s = (c.biggest.shortestSide * 0.28).clamp(14.0, 44.0);
                return Icon(
                  Icons.auto_stories_outlined,
                  size: s,
                  color: variant == HhPlaceholderVariant.navy
                      ? AppColors.accent.withValues(alpha: 0.7)
                      : AppColors.primary.withValues(alpha: 0.16),
                );
              },
            ),
          ),
        ],
      );
}

class _PatternBg extends StatelessWidget {
  final HhPlaceholderVariant variant;
  final bool shimmer;
  const _PatternBg({required this.variant, this.shimmer = false});

  @override
  Widget build(BuildContext context) {
    if (variant == HhPlaceholderVariant.navy) {
      return const DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.headerGradient),
      );
    }
    final cream = variant == HhPlaceholderVariant.cream;
    final a = cream ? AppColors.placeholderCreamA : AppColors.placeholderA;
    final b = cream ? AppColors.placeholderCreamB : AppColors.placeholderB;
    if (!shimmer) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [a, b],
          ),
        ),
      );
    }
    return Shimmer.fromColors(
      baseColor: a,
      highlightColor: AppColors.shimmerHighlight,
      period: const Duration(milliseconds: 1400),
      child: ColoredBox(color: a),
    );
  }
}
