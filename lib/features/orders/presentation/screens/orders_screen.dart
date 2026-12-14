import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_ui.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    // The list is kept alive between tab visits; refresh it quietly so a
    // status changed by the store meanwhile is not shown stale.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(ordersListProvider.notifier).revalidate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersListProvider);
    final selectedTab = ref.watch(ordersFilterProvider);
    final canPop = GoRouter.of(context).canPop();
    // The floating dock overlaps the bottom of this tab; MainShell folds its
    // height into the bottom padding.
    final bottomPad = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        showBack: canPop,
        title: canPop ? 'My orders' : null,
        titleWidget: canPop
            ? null
            : Text('My orders', style: AppTextStyles.displayMd),
      ),
      body: HhNetworkAware(
        child: Column(
          children: [
            SizedBox(
              height: 36 + AppSpacing.xs + AppSpacing.md,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.xs,
                  AppSpacing.gutter,
                  AppSpacing.md,
                ),
                itemCount: OrdersFilter.values.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, i) {
                  final t = OrdersFilter.values[i];
                  final active = selectedTab == t;
                  return Semantics(
                    selected: active,
                    button: true,
                    child: HhChip(
                      key: Key('orders_filter_${t.name}_tab'),
                      label: _label(t),
                      variant: active
                          ? HhChipVariant.active
                          : HhChipVariant.outline,
                      onTap: () =>
                          ref.read(ordersFilterProvider.notifier).state = t,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: AsyncStateView<OrderPage>(
                value: ordersAsync,
                onRetry: () => ref.read(ordersListProvider.notifier).refresh(),
                isEmpty: (page) => page.items.isEmpty,
                emptyIcon: Icons.receipt_long_outlined,
                emptyTitle: _emptyCopy(selectedTab).$1,
                emptyMessage: _emptyCopy(selectedTab).$2,
                emptyAction: AppButton(
                  label: 'Browse products',
                  fullWidth: false,
                  size: AppButtonSize.medium,
                  onTap: () => context.go(AppRoutes.home),
                ),
                loading: (_) => ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.xs,
                    AppSpacing.gutter,
                    bottomPad,
                  ),
                  itemCount: 4,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, _) => const _OrderCardSkeleton(),
                ),
                data: (page) => RevealScope(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onRefresh: () =>
                        ref.read(ordersListProvider.notifier).refresh(),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.xs,
                        AppSpacing.gutter,
                        bottomPad,
                      ),
                      itemCount: page.items.length + (page.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, i) {
                        if (i >= page.items.length) {
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => ref
                                .read(ordersListProvider.notifier)
                                .loadMore(),
                          );
                          return const Padding(
                            padding: EdgeInsets.all(AppSpacing.lg),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                  strokeWidth: 2.2,
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                            ),
                          );
                        }
                        return Reveal(
                          index: i > 8 ? 8 : i,
                          child: _OrderCard(
                            key: Key('orders_item_${i}_card'),
                            o: page.items[i],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Empty-state title and message for the selected filter, so an empty
  /// "Cancelled" tab doesn't claim the customer has never ordered.
  (String, String) _emptyCopy(OrdersFilter f) => switch (f) {
        OrdersFilter.all => (
            'No orders yet',
            'Orders you place will appear here. Start shopping to fill this section.',
          ),
        OrdersFilter.active => (
            'No active orders',
            'Orders on their way to you will appear here.',
          ),
        OrdersFilter.delivered => (
            'No delivered orders',
            'Orders that have reached you will appear here.',
          ),
        OrdersFilter.cancelled => (
            'No cancelled orders',
            'Cancelled orders will appear here.',
          ),
        OrdersFilter.returns => (
            'No returns',
            'Orders with a return request will appear here.',
          ),
      };

  String _label(OrdersFilter f) {
    switch (f) {
      case OrdersFilter.all:
        return 'All';
      case OrdersFilter.active:
        return 'Active';
      case OrdersFilter.delivered:
        return 'Delivered';
      case OrdersFilter.cancelled:
        return 'Cancelled';
      case OrdersFilter.returns:
        return 'Returns';
    }
  }
}

class _OrderCard extends ConsumerWidget {
  final OrderListItem o;
  const _OrderCard({super.key, required this.o});

  /// Orders with a reorder request in flight. A second tap used to add the
  /// whole order to the cart again. Static so it survives card rebuilds, and
  /// cleared in `finally` even if the card is gone by the time it answers.
  static final Set<String> _reorderInFlight = <String>{};

  Future<void> _reorder(BuildContext context, WidgetRef ref) async {
    if (!_reorderInFlight.add(o.id)) return;
    final repo = ref.read(ordersRepositoryProvider);
    final Either<Failure, Unit> res;
    try {
      res = await repo.reorder(o.id);
    } finally {
      _reorderInFlight.remove(o.id);
    }
    if (!context.mounted) return;
    res.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        // The server cart changed; the kept-alive cart (and badge) must reload.
        ref.invalidate(cartProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Items added back to cart')),
        );
        context.go(AppRoutes.cart);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateLabel = o.placedAt != null
        ? DateFormat('d MMM yyyy').format(o.placedAt!)
        : '';
    final look = OrderStatusLook.of(o.status);
    final stage = orderProgressStage(o.status);
    final items = '${o.itemCount} ${o.itemCount == 1 ? 'item' : 'items'}';

    return HhCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md + 2,
      ),
      onTap: () => context.push('${AppRoutes.orderDetail}/${o.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${o.orderNumber}',
                      style: AppTextStyles.labelLg,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (dateLabel.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(dateLabel, style: AppTextStyles.bodySm),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              look.badge(orderStatusText(o.status, o.statusLabel)),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          Row(
            children: [
              OrderThumbStack(images: o.thumbnails, count: o.itemCount),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // precise() keeps paise (₹242.50 used to read ₹243).
                    Text(
                      CurrencyFormatter.precise(o.total),
                      style: AppTextStyles.priceMd,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$items · ${paymentMethodText(o.paymentMethod)}',
                      style: AppTextStyles.bodySm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (stage != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OrderProgressLine(stage: stage),
          ],
          const Padding(
            padding: EdgeInsets.only(
              top: AppSpacing.md + 2,
              bottom: AppSpacing.md,
            ),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  key: Key(
                    o.active
                        ? 'orders_track_btn_${o.id}'
                        : 'orders_details_btn_${o.id}',
                  ),
                  label: o.active ? 'Track order' : 'View details',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  leadingIcon: Icon(
                    o.active
                        ? Icons.near_me_outlined
                        : Icons.receipt_long_outlined,
                  ),
                  onTap: () => context.push(
                    o.active
                        ? '${AppRoutes.orderTracking}?orderId=${o.id}'
                        : '${AppRoutes.orderDetail}/${o.id}',
                  ),
                ),
              ),
              if (o.status == 'delivered') ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    key: Key('orders_reorder_btn_${o.id}'),
                    label: 'Reorder',
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.secondary,
                    leadingIcon: const Icon(Icons.replay_rounded),
                    onTap: () => _reorder(context, ref),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Loading placeholder shaped like an [_OrderCard].
class _OrderCardSkeleton extends StatelessWidget {
  const _OrderCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HhShimmerBox(width: 150, height: 14),
                    SizedBox(height: 6),
                    HhShimmerBox(width: 84, height: 11),
                  ],
                ),
              ),
              HhShimmerBox(
                width: 76,
                height: 22,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                HhShimmerBox(
                  width: 44,
                  height: 44,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                const SizedBox(width: 4),
              ],
              const Spacer(),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  HhShimmerBox(width: 70, height: 16),
                  SizedBox(height: 6),
                  HhShimmerBox(width: 110, height: 11),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const HhShimmerBox(height: 34),
        ],
      ),
    );
  }
}
