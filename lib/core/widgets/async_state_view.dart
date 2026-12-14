import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../network/api_failure.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';

/// A shimmering placeholder block used to build loading skeletons.
class HhShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const HhShimmerBox({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

/// Error state with a message and a retry action. Never leaves a blank area.
class HhErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final EdgeInsets padding;

  const HhErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      padding: padding,
      icon: Icons.cloud_off_rounded,
      iconColor: AppColors.error,
      tint: AppColors.errorSurface,
      title: 'Something went wrong',
      message: message,
      action: onRetry == null
          ? null
          : AppButton(
              label: 'Try again',
              size: AppButtonSize.medium,
              variant: AppButtonVariant.secondary,
              fullWidth: false,
              leadingIcon: const Icon(Icons.refresh_rounded),
              onTap: onRetry,
            ),
    );
  }
}

/// Empty state with an illustration glyph, title and helpful message.
class HhEmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final EdgeInsets padding;

  const HhEmptyView({
    super.key,
    this.icon = Icons.inbox_rounded,
    required this.title,
    required this.message,
    this.action,
    this.padding = const EdgeInsets.all(AppSpacing.xxl),
  });

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      padding: padding,
      icon: icon,
      iconColor: AppColors.primary,
      tint: AppColors.surface,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Shared composition for empty and error states: a soft stacked tile with
/// the glyph, a title, a sentence of help and an optional action.
class _StateLayout extends StatelessWidget {
  final EdgeInsets padding;
  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String title;
  final String message;
  final Widget? action;

  const _StateLayout({
    required this.padding,
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NotePage(icon: icon, iconColor: iconColor, tint: tint),
              const SizedBox(height: AppSpacing.xl),
              Text(
                title,
                style: AppTextStyles.displayLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: AppTextStyles.bodyMd,
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small notebook page — ruled lines, a brass margin rule and a folded
/// corner — with the state's glyph written on it. Carnet means notebook; the
/// empty and error moments are where the brand gets to speak quietly.
class _NotePage extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color tint;
  const _NotePage({
    required this.icon,
    required this.iconColor,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The page beneath, offset like a pad.
          Transform.translate(
            offset: const Offset(6, 6),
            child: Transform.rotate(
              angle: 0.06,
              child: Container(
                width: 84,
                height: 98,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: -0.04,
            child: Container(
              width: 84,
              height: 98,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: AppShadows.soft,
              ),
              child: CustomPaint(
                painter: const _RulesPainter(),
                child: Center(
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: tint == AppColors.surface
                          ? AppColors.primarySurface
                          : tint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesPainter extends CustomPainter {
  const _RulesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rule = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var y = 18.0; y < size.height - 6; y += 12) {
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y), rule);
    }
    final margin = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(16, 6), Offset(16, size.height - 6), margin);
  }

  @override
  bool shouldRepaint(_RulesPainter old) => false;
}

/// Renders an [AsyncValue] enforcing the loading → error → empty → data
/// contract. Pass [loading] to supply a tailored shimmer skeleton.
class AsyncStateView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final WidgetBuilder? loading;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final Widget? emptyAction;

  const AsyncStateView({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.onRetry,
    this.isEmpty,
    this.emptyIcon = Icons.inbox_rounded,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage = 'There is nothing to show right now.',
    this.emptyAction,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: false,
      data: (d) {
        if (isEmpty?.call(d) ?? false) {
          return HhEmptyView(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
            action: emptyAction,
          );
        }
        return data(d);
      },
      loading: () =>
          loading?.call(context) ??
          const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2.4,
              strokeCap: StrokeCap.round,
            ),
          ),
      error: (e, _) => HhErrorView(
        message: e is Failure
            ? e.message
            : 'Something went wrong. Please try again.',
        onRetry: onRetry,
      ),
    );
  }
}
