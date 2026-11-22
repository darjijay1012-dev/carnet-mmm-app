import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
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
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.divider, width: 3),
                          ),
                        ),
                        RotationTransition(
                          turns: _spin,
                          child: CustomPaint(
                            size: const Size(120, 120),
                            painter: _ArcPainter(),
                          ),
                        ),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            size: 32,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  Text(
                    'Completing your payment securely…',
                    style: AppTextStyles.displayMd
                        .copyWith(fontSize: 20, letterSpacing: -0.3),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      "Don't close the app or press back. This will only take a few seconds.",
                      style: AppTextStyles.bodyMd
                          .copyWith(fontSize: 13, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x0A1C2951),
                            blurRadius: 12,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline_rounded,
                            size: 16, color: AppColors.success),
                        const SizedBox(width: 10),
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(text: 'Secured by '),
                              TextSpan(
                                text: 'Razorpay',
                                style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_showHelp) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      'Taking longer than usual?',
                      style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(
                          _statusMessage!,
                          key: const Key('processing_status_message'),
                          style: AppTextStyles.bodyMd
                              .copyWith(fontSize: 13, height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: 240,
                      child: AppButton(
                        key: const Key('processing_check_status_btn'),
                        label: 'Check order status',
                        isLoading: _checking,
                        onTap: _checkStatus,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: 240,
                      child: AppButton(
                        key: const Key('processing_back_to_payment_btn'),
                        label: 'Back to payment',
                        variant: AppButtonVariant.secondary,
                        onTap: _checking ? null : _backToPayment,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -1.57,
      3.14,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
