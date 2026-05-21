import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../widgets/timeline.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  static const _steps = [
    TimelineStep(label: 'Order Placed', date: '14 May, 11:30 AM', done: true),
    TimelineStep(label: 'Order Confirmed', date: '14 May, 12:15 PM', done: true),
    TimelineStep(label: 'Packed', date: '15 May, 9:00 AM', done: true),
    TimelineStep(label: 'Dispatched', date: '15 May, 2:00 PM', done: true),
    TimelineStep(label: 'Out for Delivery', date: 'Expected by 7 PM today', active: true),
    TimelineStep(label: 'Delivered', date: 'Pending', upcoming: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        titleSpacing: 0,
        title: Text('Track Shipment',
            style: AppTextStyles.titleMd
                .copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Center(
              child: Text('#HH-028491',
                  style: AppTextStyles.mono.copyWith(
                      fontSize: 11, color: AppColors.textTertiary)),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              children: [
                Text(
                  'ARRIVING',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Today by 7 PM',
                    style: AppTextStyles.displayMd
                        .copyWith(fontSize: 22, letterSpacing: -0.4)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: AppColors.accent),
                      const SizedBox(width: 4),
                      Text('Godhra – 389001',
                          style: AppTextStyles.labelMd.copyWith(
                              fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFDBE2EA),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _TrackMapPainter())),
                  const Positioned(
                    left: 40,
                    bottom: 30,
                    child: Icon(Icons.local_shipping,
                        size: 26, color: AppColors.success),
                  ),
                  const Positioned(
                    right: 80,
                    top: 50,
                    child: Icon(Icons.location_on,
                        size: 28, color: AppColors.error),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x141C2951),
                              blurRadius: 8,
                              offset: Offset(0, 2)),
                        ],
                      ),
                      child: Text(
                        '2.3 km away',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: HhCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                    alignment: Alignment.center,
                    child: Text('RK',
                        style: AppTextStyles.labelLg.copyWith(
                            color: AppColors.accent,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Riyaz Khan',
                            style: AppTextStyles.labelMd
                                .copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text('Delivery Agent · 4.9 ★',
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                    ),
                    child: const Icon(Icons.phone_rounded,
                        size: 18, color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                    child: const Icon(Icons.chat_outlined,
                        size: 18, color: AppColors.textOnPrimary),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: HhCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tracking Progress',
                      style: AppTextStyles.titleMd.copyWith(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.md + 2),
                  const HhTimeline(steps: _steps),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Divider(height: 1),
                  ),
                  Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'AWB: '),
                            TextSpan(
                              text: 'SR8290183928',
                              style: AppTextStyles.mono.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                        ),
                      ),
                      const Spacer(),
                      Text('Track on Shiprocket ↗',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Text('Items in this Order',
                style: AppTextStyles.titleMd
                    .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: 4,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSpacing.sm + 2),
              itemBuilder: (_, i) => HhProductPlaceholder(
                label: ['NB A5', 'PEN', 'GEOMETRY', 'DRAW'][i],
                variant: i % 2 == 0
                    ? HhPlaceholderVariant.cream
                    : i == 1
                        ? HhPlaceholderVariant.navy
                        : HhPlaceholderVariant.defaultPattern,
                width: 80,
                height: 80,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _TrackMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.primary.withOpacity(0.08)
      ..strokeWidth = 1;
    const cell = 32.0;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final dashed = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(50, size.height - 30)
      ..cubicTo(100, size.height * 0.4, 200, size.height * 0.4,
          size.width - 80, size.height * 0.4);
    _drawDashed(canvas, path, dashed, 6, 4);
  }

  void _drawDashed(Canvas c, Path p, Paint paint, double on, double off) {
    final metric = p.computeMetrics().first;
    double dist = 0;
    while (dist < metric.length) {
      final next = (dist + on).clamp(0, metric.length).toDouble();
      c.drawPath(metric.extractPath(dist, next), paint);
      dist = next + off;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
