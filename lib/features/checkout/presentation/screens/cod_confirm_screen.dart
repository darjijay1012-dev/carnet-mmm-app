import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../orders/domain/order_models.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../../../orders/presentation/widgets/order_ui.dart';

class CodConfirmScreen extends ConsumerWidget {
  final String orderId;
  const CodConfirmScreen({super.key, required this.orderId});

  /// How far the white summary card rides up over the navy header.
  static const double _overlap = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        bottomNavigationBar: HhStickyBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                key: const Key('cod_confirm_track_btn'),
                label: 'Track order',
                onTap: () =>
                    context.go('${AppRoutes.orderTracking}?orderId=$orderId'),
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              AppButton(
                key: const Key('cod_confirm_continue_btn'),
                label: 'Continue shopping',
                variant: AppButtonVariant.secondary,
                onTap: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
        body: Builder(
          // Inside the Scaffold body the bottom padding includes the bar.
          builder: (context) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Header(overlap: _overlap),
                Transform.translate(
                  offset: const Offset(0, -_overlap),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter,
                    ),
                    // The summary overlaps the header, so a failure is shown
                    // inside a card rather than as a bare page state.
                    child: orderAsync.when(
                      skipLoadingOnRefresh: false,
                      loading: () => const _SummarySkeleton(),
                      data: (order) => _Details(order: order),
                      error: (e, _) => HhCard(
                        shadow: AppShadows.float,
                        padding: EdgeInsets.zero,
                        child: HhErrorView(
                          message: e is Failure
                              ? e.message
                              : 'Something went wrong. Please try again.',
                          onRetry: () => ref
                              .read(orderDetailProvider(orderId).notifier)
                              .refresh(),
                        ),
                      ),
                    ),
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

/// The navy success header: ruled-paper texture, a white check that springs
/// in once, the headline and how payment works.
class _Header extends StatelessWidget {
  final double overlap;
  const _Header({required this.overlap});

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Stack(
        children: [
          const Positioned.fill(child: RuledPaper()),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              top + AppSpacing.sm,
              AppSpacing.gutter,
              overlap + AppSpacing.xxxl,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GlassIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    iconSize: 17,
                    tone: GlassTone.onNavy,
                    semanticLabel: 'Back',
                    onTap: () => _back(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: still ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 84,
                    height: 84,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.glassOnNavy,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 38,
                        color: AppColors.primary,
                        semanticLabel: 'Success',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Reveal(
                  delay: const Duration(milliseconds: 160),
                  child: Text(
                    'Order placed',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.displayLg.copyWith(
                      color: AppColors.textOnPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Reveal(
                  delay: const Duration(milliseconds: 220),
                  child: Text(
                    'Cash on delivery — pay when your order arrives.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.textOnPrimary.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The loaded order: the summary card over the header, then where it is going
/// and the bill.
class _Details extends StatelessWidget {
  final OrderDetail order;
  const _Details({required this.order});

  @override
  Widget build(BuildContext context) {
    final count = order.items.length;
    final a = order.address;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Reveal(
          delay: const Duration(milliseconds: 260),
          child: HhCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            shadow: AppShadows.float,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ORDER NUMBER', style: AppTextStyles.eyebrow),
                          const SizedBox(height: 4),
                          Text(
                            '#${order.orderNumber}',
                            style: AppTextStyles.mono.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OrderThumbStack(
                      images: [for (final it in order.items) it.thumbnail],
                      count: count,
                      size: 44,
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Divider(height: 1),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PAY ON DELIVERY',
                            style: AppTextStyles.eyebrow,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$count ${count == 1 ? 'item' : 'items'} · Cash on delivery',
                            style: AppTextStyles.bodySm,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(order.total),
                      style: AppTextStyles.priceXl,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Reveal(
          index: 1,
          delay: const Duration(milliseconds: 260),
          child: HhListGroup(
            header: 'Delivering to',
            children: [
              HhListRow(
                icon: Icons.location_on_outlined,
                title: a.name,
                subtitle: [
                  a.line1,
                  if (a.line2 != null) a.line2,
                  '${a.city} – ${a.pincode}',
                ].whereType<String>().where((e) => e.isNotEmpty).join(', '),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Reveal(
          index: 2,
          delay: const Duration(milliseconds: 260),
          child: HhListGroup(
            header: 'Bill details',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  children: [
                    HhKeyValueRow(
                      label: 'Subtotal',
                      value: CurrencyFormatter.format(order.subtotal),
                    ),
                    HhKeyValueRow(
                      label: 'Delivery',
                      value: order.delivery == 0
                          ? 'Free'
                          : CurrencyFormatter.format(order.delivery),
                      valueColor:
                          order.delivery == 0 ? AppColors.success : null,
                    ),
                    if (order.discount > 0)
                      HhKeyValueRow(
                        label: 'Discount',
                        value: '− ${CurrencyFormatter.format(order.discount)}',
                        valueColor: AppColors.success,
                      ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Divider(height: 1),
                    ),
                    HhKeyValueRow(
                      label: 'Total',
                      value: CurrencyFormatter.format(order.total),
                      emphasize: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Loading placeholder shaped like the summary card.
class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      shadow: AppShadows.float,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HhShimmerBox(width: 90, height: 10),
                    SizedBox(height: 8),
                    HhShimmerBox(width: 150, height: 16),
                  ],
                ),
              ),
              HhShimmerBox(
                width: 76,
                height: 44,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Divider(height: 1),
          ),
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HhShimmerBox(width: 110, height: 10),
                    SizedBox(height: 8),
                    HhShimmerBox(width: 140, height: 11),
                  ],
                ),
              ),
              HhShimmerBox(width: 90, height: 26),
            ],
          ),
        ],
      ),
    );
  }
}
