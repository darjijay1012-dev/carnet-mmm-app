import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum HhPlaceholderVariant { defaultPattern, cream, navy }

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
              errorBuilder: (_, __, ___) => _patternFallback(),
            )
          else if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: fit,
              placeholder: (_, __) => _PatternBg(variant: variant),
              errorWidget: (_, __, ___) => _patternFallback(),
            )
          else ...[
            _PatternBg(variant: variant),
            Center(
                child: _PlaceholderLabel(
                    text: label, fontSize: labelFontSize)),
          ],
          if (overlay != null) overlay!,
          if (topLeft != null)
            Positioned(top: AppSpacing.sm, left: AppSpacing.sm, child: topLeft!),
          if (topRight != null)
            Positioned(top: AppSpacing.sm, right: AppSpacing.sm, child: topRight!),
          if (bottomLeft != null)
            Positioned(bottom: AppSpacing.sm, left: AppSpacing.sm, child: bottomLeft!),
          if (bottomRight != null)
            Positioned(bottom: AppSpacing.sm, right: AppSpacing.sm, child: bottomRight!),
        ],
      ),
    );

    if (aspectRatio != null) {
      content = AspectRatio(aspectRatio: aspectRatio!, child: content);
    } else if (width != null || height != null) {
      content = SizedBox(width: width, height: height, child: content);
    }

    return margin == EdgeInsets.zero ? content : Padding(padding: margin, child: content);
  }

  Widget _patternFallback() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _PatternBg(variant: variant),
        Center(
            child: _PlaceholderLabel(text: label, fontSize: labelFontSize)),
      ],
    );
  }
}

class _PatternBg extends StatelessWidget {
  final HhPlaceholderVariant variant;
  const _PatternBg({required this.variant});

  @override
  Widget build(BuildContext context) {
    if (variant == HhPlaceholderVariant.navy) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryLight],
          ),
        ),
      );
    }
    return Shimmer.fromColors(
      baseColor: variant == HhPlaceholderVariant.cream
          ? AppColors.placeholderCreamA
          : AppColors.placeholderA,
      highlightColor: variant == HhPlaceholderVariant.cream
          ? AppColors.placeholderCreamB
          : AppColors.placeholderB,
      child: Container(
        color: variant == HhPlaceholderVariant.cream
            ? AppColors.placeholderCreamA
            : AppColors.placeholderA,
      ),
    );
  }
}

class _PlaceholderLabel extends StatelessWidget {
  final String text;
  final double fontSize;
  const _PlaceholderLabel({required this.text, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.9),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: GoogleFonts.jetBrainsMono(
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color: AppColors.primary.withOpacity(0.55),
          letterSpacing: -0.2,
          height: 1.2,
        ),
      ),
    );
  }
}
