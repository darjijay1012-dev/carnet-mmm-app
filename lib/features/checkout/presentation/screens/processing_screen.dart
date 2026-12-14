import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../orders/data/orders_repository.dart';

/// Shown while the native Razorpay sheet is open. The payment screen drives
/// navigation off of the Razorpay callbacks — this screen does NOT
/// auto-navigate (which would race with real callback handling).
///
/// If no callback arrives (e.g. lost across a UPI app switch), after
/// [_helpAfter] the customer gets "Check order status", which asks the server.
/// It only leaves for the confirmation screen once the order is PAID: leaving
/// the payment screen underneath cancels an unpaid pending order.
class ProcessingScreen extends ConsumerStatefulWidget {
  final String? orderId;
  const ProcessingScreen({super.key, this.orderId});

  @override
  ConsumerState<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends ConsumerState<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  static const _helpAfter = Duration(seconds: 30);

  late final AnimationController _spin;
  Timer? _helpTimer;
  bool _showHelp = false;
  bool _checking = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _helpTimer = Timer(_helpAfter, () {
      if (mounted) setState(() => _showHelp = true);
    });
  }

  @override
  void dispose() {
    _helpTimer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final orderId = widget.orderId;
    if (_checking) return;
    if (orderId == null || orderId.isEmpty) {
      _backToPayment();
      return;
    }
    setState(() {
      _checking = true;
      _statusMessage = null;
    });
    final res = await ref.read(ordersRepositoryProvider).detail(orderId);
    if (!mounted) return;
    setState(() => _checking = false);
    res.fold(
      (f) => setState(() => _statusMessage =
          "Couldn't check right now (${f.message}). Try again in a moment."),
      (order) {
        final pay = order.payment.status;
        if (pay == 'paid') {
          ref.invalidate(cartProvider);
          context.go('${AppRoutes.confirmation}?orderId=$orderId');
        } else if (pay == 'failed' ||
            pay == 'cancelled' ||
            order.status == 'cancelled') {
          setState(() => _statusMessage =
              "This payment didn't go through. Go back to retry or cancel.");
        } else {
          setState(() => _statusMessage =
              "We haven't received a confirmed payment yet. If you just paid, "
              'check again in a minute. Otherwise go back to retry.');
        }
      },
    );
  }

  /// Back to the payment screen, which still holds the pending order and
  /// offers "Retry payment" / cancel.
  void _backToPayment() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.cart);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onNavySoft = AppColors.textOnPrimary.withValues(alpha: 0.7);
    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: AppColors.primaryDeep,
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppColors.headerGradient),
            child: Stack(
              children: [
                const Positioned.fill(child: RuledPaper()),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.xxxl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.1),
                                      width: 3,
                                    ),
                                  ),
                                ),
                                RotationTransition(
                                  turns: _spin,
                                  child: const CustomPaint(
                                    size: Size(140, 140),
                                    painter: _ArcPainter(),
                                  ),
                                ),
                                Glass(
                                  tone: GlassTone.onNavy,
                                  borderRadius: BorderRadius.circular(48),
                                  child: const SizedBox(
                                    width: 96,
                                    height: 96,
                                    child: Icon(
                                      Icons.lock_rounded,
                                      size: 34,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                              .animate()
                              .fadeIn(duration: AppMotion.slow)
                              .scale(
                                begin: const Offset(0.85, 0.85),
                                end: const Offset(1, 1),
                                duration: AppMotion.slow,
                                curve: AppMotion.emphasized,
                              ),
                          const SizedBox(height: AppSpacing.xxxl + 4),
                          Text(
                            'Completing your payment securely',
                            style: AppTextStyles.displayMd.copyWith(
                              color: AppColors.textOnPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 290),
                            child: Text(
                              "Don't close the app or press back. This will only take a few seconds.",
                              style: AppTextStyles.bodyMd.copyWith(
                                color: onNavySoft,
                                fontSize: 13.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          Glass(
                            tone: GlassTone.onNavy,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: 9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_user_outlined,
                                  size: 15,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: 8),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(text: 'Secured by '),
                                      TextSpan(
                                        text: 'Razorpay',
                                        style: AppTextStyles.labelMd.copyWith(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textOnPrimary,
                                        ),
                                      ),
                                    ],
                                    style: AppTextStyles.bodyMd.copyWith(
                                      fontSize: 12.5,
                                      color: onNavySoft,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedSize(
                            duration: AppMotion.slow,
                            curve: AppMotion.emphasized,
                            child: !_showHelp
                                ? const SizedBox(width: 240)
                                : Column(
                                    children: [
                                      const SizedBox(height: AppSpacing.xxxl),
                                      Text(
                                        'Taking longer than usual?',
                                        style: AppTextStyles.labelLg.copyWith(
                                          color: AppColors.textOnPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      if (_statusMessage != null) ...[
                                        const SizedBox(height: AppSpacing.sm),
                                        ConstrainedBox(
                                          constraints:
                                              const BoxConstraints(maxWidth: 300),
                                          child: Text(
                                            _statusMessage!,
                                            key: const Key(
                                                'processing_status_message'),
                                            style: AppTextStyles.bodyMd.copyWith(
                                              fontSize: 13,
                                              color: onNavySoft,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: AppSpacing.lg),
                                      SizedBox(
                                        width: 260,
                                        child: AppButton(
                                          key: const Key(
                                              'processing_check_status_btn'),
                                          label: 'Check order status',
                                          variant: AppButtonVariant.accent,
                                          isLoading: _checking,
                                          onTap: _checkStatus,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      SizedBox(
                                        width: 260,
                                        child: AppButton(
                                          key: const Key(
                                              'processing_back_to_payment_btn'),
                                          label: 'Back to payment',
                                          variant: AppButtonVariant.secondary,
                                          onTap: _checking ? null : _backToPayment,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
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

/// A gold arc with a fading tail, spun by the screen's controller.
class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0),
          AppColors.accent,
        ],
        stops: const [0.0, 0.42],
        transform: const GradientRotation(-1.57),
      ).createShader(rect)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -1.57, 2.64, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
