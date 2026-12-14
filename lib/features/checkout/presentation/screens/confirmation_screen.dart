import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../orders/domain/order_models.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/checkout_provider.dart';

class ConfirmationScreen extends ConsumerStatefulWidget {
  final String orderId;
  const ConfirmationScreen({super.key, required this.orderId});

  @override
  ConsumerState<ConfirmationScreen> createState() =>
      _ConfirmationScreenState();
}

class _ConfirmationScreenState extends ConsumerState<ConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 120),
          () => HapticFeedback.lightImpact());
      ref.read(checkoutProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailPollingProvider(widget.orderId));
    final order = orderAsync.valueOrNull;

    // The celebration doesn't wait for the network: the hero renders at once
    // and the order card fills in when the order loads.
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
                key: const Key('confirmation_track_order_btn'),
                label: 'Track order',
                leadingIcon: const Icon(Icons.local_shipping_outlined),
                onTap: () => context.go(
                    '${AppRoutes.orderTracking}?orderId=${widget.orderId}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                key: const Key('confirmation_continue_shopping_btn'),
                label: 'Continue shopping',
                variant: AppButtonVariant.secondary,
                onTap: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 150,
              ),
              child: Column(
                children: [
                  _Hero(order: order),
                  Transform.translate(
                    offset: const Offset(0, -64),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      child: _OrderCardSlot(
                        value: orderAsync,
                        onRetry: () => ref.invalidate(
                          orderDetailPollingProvider(widget.orderId),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // The payment receipt drops in at the top like a system alert,
            // then tucks itself away.
            if (order != null)
              Positioned(
                top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
                left: 0,
                right: 0,
                child: Center(child: _ReceiptIsland(order: order)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Small ink-glass pill, "✓ Paid ₹1,240" (or the cash-on-delivery amount),
/// that drops from the top edge once the order loads and leaves on its own.
class _ReceiptIsland extends StatelessWidget {
  final OrderDetail order;
  const _ReceiptIsland({required this.order});

  @override
  Widget build(BuildContext context) {
    final paid = order.payment.status.toLowerCase() == 'paid';
    final amount = CurrencyFormatter.format(order.total);
    return IgnorePointer(
      child: Glass(
        tone: GlassTone.ink,
        borderRadius: BorderRadius.circular(AppRadius.full),
        padding: const EdgeInsets.fromLTRB(6, 6, AppSpacing.lg, 6),
        shadow: AppShadows.float,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: paid ? AppColors.success : AppColors.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                paid ? Icons.check_rounded : Icons.payments_outlined,
                size: 14,
                color: paid ? Colors.white : AppColors.textOnAccent,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Text(
              paid ? 'Paid $amount' : 'Pay $amount on delivery',
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.textOnPrimary,
                fontSize: 13.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 700.ms, duration: AppMotion.base)
        .scaleXY(
          begin: 0.7,
          end: 1,
          delay: 700.ms,
          duration: AppMotion.slow,
          curve: AppMotion.spring,
          alignment: Alignment.topCenter,
        )
        .moveY(
          begin: -18,
          end: 0,
          delay: 700.ms,
          duration: AppMotion.slow,
          curve: AppMotion.settle,
        )
        .then(delay: 2600.ms)
        .fadeOut(duration: AppMotion.base, curve: AppMotion.exit)
        .moveY(end: -18, duration: AppMotion.base, curve: AppMotion.exit);
  }
}

/// Navy top half: the success mark bursting in, the headline, one line about
/// what happens next.
class _Hero extends StatelessWidget {
  final OrderDetail? order;
  const _Hero({this.order});

  String get _subtitle {
    final o = order;
    if (o == null || o.items.isEmpty) {
      return 'Thank you for shopping with Carnet.';
    }
    if (o.items.length == 1) return 'Your ${o.items.first.name} is on its way.';
    return 'Your ${o.items.length} items are on their way.';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Stack(
        children: [
          const Positioned.fill(child: RuledPaper()),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              top + AppSpacing.xxl,
              AppSpacing.xxl,
              64 + AppSpacing.xxxl,
            ),
            child: Center(
              child: Column(
                children: [
                  const _SuccessBurst(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Order placed!',
                    style: AppTextStyles.displayXl.copyWith(
                      color: AppColors.textOnPrimary,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 380.ms, duration: AppMotion.slow)
                      .moveY(
                        begin: 14,
                        end: 0,
                        delay: 380.ms,
                        duration: AppMotion.slow,
                        curve: AppMotion.emphasized,
                      ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: AppMotion.base,
                    child: Text(
                      _subtitle,
                      key: ValueKey(_subtitle),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textOnPrimary.withValues(alpha: 0.72),
                      ),
                    ),
                  ).animate().fadeIn(delay: 500.ms, duration: AppMotion.slow),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The white order card that overlaps the navy hero: loading skeleton,
/// error with retry, or the order.
class _OrderCardSlot extends StatelessWidget {
  final AsyncValue<OrderDetail> value;
  final VoidCallback onRetry;
  const _OrderCardSlot({required this.value, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final Widget child;
    final order = value.valueOrNull;
    if (order != null) {
      child = _OrderCard(key: const ValueKey('order'), order: order);
    } else if (value.hasError) {
      final e = value.error;
      child = _CardShell(
        key: const ValueKey('error'),
        child: HhErrorView(
          padding: const EdgeInsets.all(AppSpacing.md),
          message: e is Failure
              ? e.message
              : 'We could not load your order. Your order is placed.',
          onRetry: onRetry,
        ),
      );
    } else {
      child = const _CardShell(
        key: ValueKey('loading'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HhShimmerBox(width: 56, height: 56),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HhShimmerBox(width: 140, height: 14),
                      SizedBox(height: 8),
                      HhShimmerBox(width: 100, height: 10),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xl),
            HhShimmerBox(width: double.infinity, height: 6),
            SizedBox(height: AppSpacing.lg),
            HhShimmerBox(width: 180, height: 12),
          ],
        ),
      );
    }
    return AnimatedSwitcher(
      duration: AppMotion.base,
      switchInCurve: AppMotion.emphasized,
      child: child,
    )
        .animate()
        .fadeIn(delay: 520.ms, duration: AppMotion.slow)
        .moveY(
          begin: 28,
          end: 0,
          delay: 520.ms,
          duration: AppMotion.slow,
          curve: AppMotion.emphasized,
        );
  }
}

class _CardShell extends StatelessWidget {
  final Widget child;
  const _CardShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x241C2951),
            blurRadius: 40,
            offset: Offset(0, 18),
            spreadRadius: -12,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderDetail order;
  const _OrderCard({super.key, required this.order});

  String get _arrivingTitle {
    // Set by the store from the admin panel; until then say so plainly.
    final d = order.expectedDelivery;
    if (d == null) return 'Delivery date coming soon';
    return 'Arriving ${DateFormat('EEEE').format(d)}';
  }

  String get _arrivingCaption {
    final d = order.expectedDelivery;
    return d == null
        ? 'Shared once the store confirms your order'
        : DateFormat('d MMM yyyy').format(d);
  }

  /// 0 = ordered, 1 = shipped, 2 = delivered.
  int get _stage {
    final s = order.status.toLowerCase();
    if (s == 'delivered') return 2;
    if (s == 'dispatched' || s.contains('ship') || s == 'out_for_delivery') {
      return 1;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final first = order.items.isNotEmpty ? order.items.first : null;
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: HhProductPlaceholder(
                      label: first?.brand ?? 'Item',
                      imageUrl: first?.thumbnail,
                      width: 58,
                      height: 58,
                      borderRadius: BorderRadius.circular(AppRadius.md - 1),
                    ),
                  ),
                  if (order.items.length > 1)
                    Positioned(
                      right: -6,
                      bottom: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(color: AppColors.surface, width: 2),
                        ),
                        child: Text(
                          '+${order.items.length - 1}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 10,
                            color: AppColors.textOnPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_arrivingTitle, style: AppTextStyles.titleLg),
                    const SizedBox(height: 2),
                    Text(
                      _arrivingCaption,
                      style: AppTextStyles.bodySm.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _Tracker(stage: _stage),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: _Fact(
                  icon: Icons.receipt_long_outlined,
                  caption: 'Order',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: order.orderNumber));
                      HapticFeedback.selectionClick();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text('Order ID copied')),
                        );
                    },
                    child: Row(
                      key: const Key('confirmation_order_id_copy'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '#${order.orderNumber}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.mono.copyWith(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.copy_rounded,
                          size: 13,
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Fact(
                  icon: Icons.location_on_outlined,
                  caption: 'Delivering to',
                  child: Text(
                    '${order.address.city} – ${order.address.pincode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppColors.successSurface,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sync_rounded, size: 13, color: AppColors.success)
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(duration: 2400.ms),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Status: ${order.statusLabel} · updates live',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11.5,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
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

class _Fact extends StatelessWidget {
  final IconData icon;
  final String caption;
  final Widget child;
  const _Fact({required this.icon, required this.caption, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(caption, style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
              const SizedBox(height: 1),
              child,
            ],
          ),
        ),
      ],
    );
  }
}

/// Ordered → Shipped → Delivered, filling to the current stage.
class _Tracker extends StatelessWidget {
  final int stage;
  const _Tracker({required this.stage});

  static const _labels = ['Ordered', 'Shipped', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 14,
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: stage / 2),
                    duration: 900.ms,
                    curve: AppMotion.emphasized,
                    builder: (_, v, _) => Container(
                      height: 4,
                      width: 7 + (w - 14) * v,
                      margin: const EdgeInsets.only(left: 7),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ),
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: (w - 14) * (i / 2),
                      child: _Dot(done: i <= stage, current: i == stage),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: Text(
                  _labels[i],
                  textAlign: i == 0
                      ? TextAlign.left
                      : i == 2
                          ? TextAlign.right
                          : TextAlign.center,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11.5,
                    color: i <= stage ? AppColors.textPrimary : AppColors.textTertiary,
                    fontWeight: i == stage ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final bool done;
  final bool current;
  const _Dot({required this.done, required this.current});

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : AppColors.surface,
        border: Border.all(
          color: done ? AppColors.primary : AppColors.stroke,
          width: done ? 3.5 : 1.5,
        ),
        boxShadow: current
            ? [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.55),
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
    );
    if (!current) return dot;
    return dot
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 1, end: 1.12, duration: 900.ms, curve: Curves.easeInOut);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Success mark
// ─────────────────────────────────────────────────────────────────────────────

/// A white disc with a navy check that pops in, a ring that expands off it,
/// and a burst of brand-coloured paper flecks thrown outward.
class _SuccessBurst extends StatefulWidget {
  const _SuccessBurst();

  @override
  State<_SuccessBurst> createState() => _SuccessBurstState();
}

class _SuccessBurstState extends State<_SuccessBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final List<_Fleck> _flecks;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    const palette = [
      AppColors.accent,
      AppColors.accent,
      Color(0xFFF6C870),
      Colors.white,
      Colors.white,
      AppColors.success,
    ];
    _flecks = List.generate(34, (i) {
      final angle = (i / 34) * math.pi * 2 + rnd.nextDouble() * 0.35;
      return _Fleck(
        angle: angle,
        distance: 0.78 + rnd.nextDouble() * 0.5,
        size: 4 + rnd.nextDouble() * 5,
        spin: (rnd.nextDouble() - 0.5) * 9,
        color: palette[rnd.nextInt(palette.length)],
        rect: rnd.nextBool(),
      );
    });
    final reduce = WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 168.0;
    return Semantics(
      label: 'Order placed successfully',
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final pop = Curves.elasticOut.transform(
              (t / 0.55).clamp(0.0, 1.0),
            );
            final check = AppMotion.emphasized.transform(
              ((t - 0.18) / 0.4).clamp(0.0, 1.0),
            );
            return CustomPaint(
              painter: _BurstPainter(t: t, flecks: _flecks),
              child: Center(
                child: Transform.scale(
                  scale: 0.2 + 0.8 * pop,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.35),
                          blurRadius: 36,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _CheckPainter(progress: check),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Fleck {
  final double angle;
  final double distance;
  final double size;
  final double spin;
  final Color color;
  final bool rect;
  const _Fleck({
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.color,
    required this.rect,
  });
}

class _BurstPainter extends CustomPainter {
  final double t;
  final List<_Fleck> flecks;
  _BurstPainter({required this.t, required this.flecks});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.width / 2;

    // Expanding ring.
    final ringT = ((t - 0.12) / 0.6).clamp(0.0, 1.0);
    if (ringT > 0 && ringT < 1) {
      final r = 42 + (maxR - 42) * Curves.easeOut.transform(ringT);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - ringT) + 0.5
          ..color = Colors.white.withValues(alpha: 0.5 * (1 - ringT)),
      );
    }

    // Flecks thrown outward, then fading.
    final burstT = ((t - 0.1) / 0.9).clamp(0.0, 1.0);
    if (burstT <= 0) return;
    final travel = Curves.easeOutCubic.transform(burstT);
    final fade = burstT < 0.6 ? 1.0 : (1 - (burstT - 0.6) / 0.4);
    final p = Paint();
    for (final f in flecks) {
      final d = 40 + (maxR * f.distance - 40) * travel;
      final pos = c + Offset(math.cos(f.angle) * d, math.sin(f.angle) * d);
      p.color = f.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(f.spin * burstT);
      if (f.rect) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: f.size,
              height: f.size * 0.55,
            ),
            const Radius.circular(1),
          ),
          p,
        );
      } else {
        canvas.drawCircle(Offset.zero, f.size * 0.38, p);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// A check mark drawn stroke by stroke.
class _CheckPainter extends CustomPainter {
  final double progress;
  _CheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width;
    final a = Offset(w * 0.3, w * 0.52);
    final b = Offset(w * 0.44, w * 0.65);
    final cc = Offset(w * 0.71, w * 0.37);
    final path = Path()..moveTo(a.dx, a.dy);
    const split = 0.4;
    if (progress < split) {
      final k = progress / split;
      path.lineTo(a.dx + (b.dx - a.dx) * k, a.dy + (b.dy - a.dy) * k);
    } else {
      path.lineTo(b.dx, b.dy);
      final k = (progress - split) / (1 - split);
      path.lineTo(b.dx + (cc.dx - b.dx) * k, b.dy + (cc.dy - b.dy) * k);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
