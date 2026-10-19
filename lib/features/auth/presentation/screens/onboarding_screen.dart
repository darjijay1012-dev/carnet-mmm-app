import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../providers/auth_provider.dart';

class _OnboardPage {
  final String title;
  final String body;
  final Widget illustration;
  const _OnboardPage(this.title, this.body, this.illustration);
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  late final List<_OnboardPage> _pages = const [
    _OnboardPage(
      'Premium Stationery for Every Need',
      "From school supplies to office essentials — discover hundreds of quality products from Carnet's trusted collection.",
      _FlatlayIllustration(),
    ),
    _OnboardPage(
      'Fast Delivery Across Godhra & Panchmahal',
      'Order by evening and get your stationery at your door — same-day delivery available within Godhra city.',
      _DeliveryIllustration(),
    ),
    _OnboardPage(
      'Pay Your Way — UPI, Cards, or COD',
      'Choose from UPI, credit/debit cards, net banking, or simply pay cash on delivery — safe, fast, and flexible.',
      _PaymentIllustration(),
    ),
  ];

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    }
  }

  void _back() {
    if (_index > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  /// "Get Started" / "Skip": browse as a guest. Unchanged guest-first flow —
  /// the sign-in sheet appears only when a protected action needs it.
  Future<void> _finish() => _completeAndGo(AppRoutes.home);

  Future<void> _openLogin() => _completeAndGo(AppRoutes.login);

  Future<void> _openRegister() => _completeAndGo(AppRoutes.signup);

  /// Onboarding is marked seen whichever way the customer leaves it, so the
  /// carousel never comes back on the next launch.
  Future<void> _completeAndGo(String route) async {
    await ref.read(onboardingProvider.notifier).complete();
    if (!mounted) return;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                key: const Key('onboarding_page_view'),
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _OnboardPageView(page: _pages[i]),
              ),
            ),
            _Footer(
              index: _index,
              total: _pages.length,
              isLast: _isLast,
              onNext: _next,
              onBack: _back,
              onSkip: _finish,
              onLogin: _openLogin,
              onRegister: _openRegister,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPageView extends StatelessWidget {
  final _OnboardPage page;
  const _OnboardPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(pad - 8, AppSpacing.sm, pad - 8, 0),
      // Scrollable so a short screen clips nothing: the last page's footer
      // (Get Started + Log in / Create account) is taller than the others.
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.05,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: page.illustration,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                        page.title,
                        style: AppTextStyles.displayLg.copyWith(
                          letterSpacing: -0.5,
                          height: 1.25,
                        ),
                      )
                      .animate(key: ValueKey('t-${page.title}'))
                      .fadeIn(duration: 380.ms)
                      .slideY(begin: 0.15, end: 0, duration: 380.ms),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                        page.body,
                        style: AppTextStyles.bodyLg.copyWith(height: 1.6),
                      )
                      .animate(key: ValueKey('b-${page.title}'))
                      .fadeIn(delay: 100.ms, duration: 380.ms)
                      .slideY(
                        begin: 0.15,
                        end: 0,
                        delay: 100.ms,
                        duration: 380.ms,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final int index;
  final int total;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  const _Footer({
    required this.index,
    required this.total,
    required this.isLast,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xxl),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(total, (i) {
                  final active = i == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 6,
                    width: active ? 22 : 6,
                    decoration: BoxDecoration(
                      color: active ? AppColors.accent : AppColors.stroke,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  );
                }),
              ),
              Text(
                '0${index + 1} / 0$total',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (isLast) ...[
            AppButton(
              key: const Key('onboarding_get_started_btn'),
              label: 'Get Started',
              onTap: onNext,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Browse as a guest, or sign in to track orders and save addresses.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 11.5,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    key: const Key('onboarding_login_btn'),
                    label: 'Log in',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.medium,
                    onTap: onLogin,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    key: const Key('onboarding_register_btn'),
                    label: 'Create account',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.medium,
                    onTap: onRegister,
                  ),
                ),
              ],
            ),
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  key: Key(
                    index == 0 ? 'onboarding_skip_btn' : 'onboarding_back_btn',
                  ),
                  onPressed: index == 0 ? onSkip : onBack,
                  child: Text(
                    index == 0 ? 'Skip' : '← Back',
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: AppButton(
                    key: const Key('onboarding_next_btn'),
                    label: 'Next →',
                    onTap: onNext,
                    size: AppButtonSize.medium,
                    fullWidth: true,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// =================== Illustrations =====================

class _FlatlayIllustration extends StatelessWidget {
  const _FlatlayIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceVariant,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _IlloTile(
                    label: 'NOTEBOOK FLATLAY',
                    variant: HhPlaceholderVariant.cream,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _IlloTile(
                    label: 'PEN SET',
                    variant: HhPlaceholderVariant.navy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    alignment: Alignment.center,
                    child: _MonoLabel('RULER'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: _IlloTile(
                    label: 'GEOMETRY + WATERCOLOUR',
                    variant: HhPlaceholderVariant.defaultPattern,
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

class _IlloTile extends StatelessWidget {
  final String label;
  final HhPlaceholderVariant variant;
  const _IlloTile({required this.label, required this.variant});

  @override
  Widget build(BuildContext context) {
    return HhProductPlaceholder(
      label: label,
      variant: variant,
      borderRadius: BorderRadius.circular(AppRadius.md),
      labelFontSize: 9,
    );
  }
}

class _MonoLabel extends StatelessWidget {
  final String text;
  const _MonoLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _DeliveryIllustration extends StatelessWidget {
  const _DeliveryIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: const Color(0xFFDBE2EA)),
        CustomPaint(painter: _MapPainter()),
        // Pin
        const Align(
          alignment: Alignment(0, -0.4),
          child: Icon(Icons.location_on, size: 36, color: AppColors.error),
        ),
        // Delivery box
        Center(
          child: Container(
            width: 140,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFA56D32),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2E000000),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    'CARNET',
                    style: AppTextStyles.mono.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 110,
                  height: 3,
                  color: Colors.black.withOpacity(0.15),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 80,
                  height: 3,
                  color: Colors.black.withOpacity(0.15),
                ),
              ],
            ),
          ),
        ),
        // Location chip
        Positioned(
          bottom: AppSpacing.lg,
          left: AppSpacing.lg,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x141C2951),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 14,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 6),
                Text(
                  'Godhra · Panchmahal',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.primary.withOpacity(0.08)
      ..strokeWidth = 1;
    const cell = 40.0;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final road = Paint()
      ..color = AppColors.primary.withOpacity(0.15)
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.45,
        size.width * 0.55,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.7,
        size.width,
        size.height * 0.55,
      );
    canvas.drawPath(path, road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _PaymentIllustration extends StatelessWidget {
  const _PaymentIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rings
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.accent.withOpacity(0.18),
                width: 2,
              ),
            ),
          ),
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.accent.withOpacity(0.28),
                width: 2,
              ),
            ),
          ),
          // Phone mock
          Container(
            width: 130,
            height: 200,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x401C2951),
                  blurRadius: 40,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.successSurface,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Payment Success',
                    style: AppTextStyles.labelMd.copyWith(fontSize: 8),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹330',
                    style: AppTextStyles.priceMd.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 2,
                    width: double.infinity,
                    color: AppColors.surfaceVariant,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 2,
                    width: 70,
                    color: AppColors.surfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          // Floating chips
          const Positioned(top: 20, left: 20, child: _PayChip(label: 'UPI')),
          const Positioned(
            top: 50,
            right: 16,
            child: _PayChip(label: 'Visa •••• 4242', dark: true),
          ),
          const Positioned(
            bottom: 24,
            right: 20,
            child: _PayChip(label: 'COD', gold: true),
          ),
          const Positioned(
            bottom: 16,
            left: 24,
            child: _PayChip(label: 'RuPay'),
          ),
        ],
      ),
    );
  }
}

class _PayChip extends StatelessWidget {
  final String label;
  final bool dark;
  final bool gold;
  const _PayChip({required this.label, this.dark = false, this.gold = false});

  @override
  Widget build(BuildContext context) {
    final bg = dark
        ? AppColors.primary
        : gold
        ? AppColors.accent
        : AppColors.surface;
    final fg = dark ? AppColors.textOnPrimary : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: dark || gold
            ? null
            : const [
                BoxShadow(
                  color: Color(0x141C2951),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          fontSize: 11,
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
