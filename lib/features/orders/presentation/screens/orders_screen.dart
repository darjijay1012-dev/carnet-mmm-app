import 'package:flutter/material.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fpdart/fpdart.dart' show Either, Unit;
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';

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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('My Orders', style: AppTextStyles.titleLg),
      ),
      body: HhNetworkAware(child: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  for (final t in OrdersFilter.values)
                    GestureDetector(
                      key: Key('orders_filter_${t.name}_tab'),
                      onTap: () =>
                          ref.read(ordersFilterProvider.notifier).state = t,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: selectedTab == t
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          _label(t),
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: selectedTab == t
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                            fontWeight: selectedTab == t
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AsyncStateView<OrderPage>(
              value: ordersAsync,
              onRetry: () => ref.read(ordersListProvider.notifier).refresh(),
              isEmpty: (page) => page.items.isEmpty,
              emptyIcon: Icons.receipt_long_outlined,
              emptyTitle: 'No orders yet',
              emptyMessage:
                  'Orders you place will appear here. Start shopping to fill this section.',
              emptyAction: AppButton(
                label: 'Browse Products',
                fullWidth: false,
                onTap: () => context.go(AppRoutes.home),
              ),
              loading: (_) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: 4,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, __) => const HhShimmerBox(height: 140),
              ),
              data: (page) => RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () =>
                    ref.read(ordersListProvider.notifier).refresh(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: page.items.length + (page.hasMore ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm + 2),
                  itemBuilder: (_, i) {
                    if (i >= page.items.length) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => ref.read(ordersListProvider.notifier).loadMore(),
                      );
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }
                    return _OrderCard(
                      key: Key('orders_item_${i}_card'),
                      o: page.items[i],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      )),
    );
  }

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

  Color _statusBg() {
    if (o.active) return AppColors.accentSurface;
    if (o.status == 'delivered') return AppColors.successSurface;
    if (o.status == 'cancelled') return AppColors.errorSurface;
    return AppColors.surfaceVariant;
  }

  Color _statusColor() {
    if (o.active) return AppColors.accent;
    if (o.status == 'delivered') return AppColors.success;
    if (o.status == 'cancelled') return AppColors.error;
    return AppColors.textSecondary;
  }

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

    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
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
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      // precise() keeps paise (₹242.50 used to read ₹243).
                      '${o.itemCount} ${o.itemCount == 1 ? 'item' : 'items'} · ${CurrencyFormatter.precise(o.total)} · ${o.paymentMethod.toUpperCase()}',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusBg(),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  o.statusLabel,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: _statusColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (dateLabel.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(dateLabel, style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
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
                  label: o.active ? 'Track Order' : 'View Details',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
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
