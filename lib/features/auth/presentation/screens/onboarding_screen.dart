import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_widgets.dart';

class _OnboardPage {
  final String title;
  final String body;
  final String image;
  const _OnboardPage(this.title, this.body, this.image);
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  static const List<_OnboardPage> _pages = [
    _OnboardPage(
      'Premium stationery for every need',
      "From school supplies to office essentials — discover hundreds of quality products from Carnet's trusted collection.",
      AppAssets.splashBg,
    ),
    _OnboardPage(
      'Delivery across Godhra & Panchmahal',
      'Order from home and get your stationery delivered to your door. We share the delivery date for each order once it is confirmed.',
      AppAssets.paperReams,
    ),
    _OnboardPage(
      'Pay your way — UPI, cards or COD',
      'Choose from UPI, credit/debit cards, net banking, or simply pay cash on delivery — safe, fast, and flexible.',
      AppAssets.notebookStack,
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
        duration: AppMotion.slow,
        curve: AppMotion.emphasized,
      );
    }
  }

  void _back() {
    if (_index > 0) {
      _controller.previousPage(
        duration: AppMotion.slow,
        curve: AppMotion.emphasized,
      );
    }
  }

  /// "Get started" / "Skip": browse as a guest. Unchanged guest-first flow —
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  _TopBar(showSkip: !_isLast, onSkip: _finish),
                  Expanded(
                    child: PageView.builder(
                      key: const Key('onboarding_page_view'),
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => _OnboardPageView(
                        page: _pages[i],
                        index: i,
                        controller: _controller,
                      ),
                    ),
                  ),
                  _Footer(
                    index: _index,
                    total: _pages.length,
                    isLast: _isLast,
                    onNext: _next,
                    onBack: _back,
                    onLogin: _openLogin,
                    onRegister: _openRegister,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wordmark on the left, a quiet "Skip" on the right (until the last page,
/// where "Get started" does the same thing).
class _TopBar extends StatelessWidget {
  final bool showSkip;
  final VoidCallback onSkip;
  const _TopBar({required this.showSkip, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.gutter,
          right: AppSpacing.md,
        ),
        child: Row(
          children: [
            const CarnetWordmark(size: 22, color: AppColors.primary),
            const Spacer(),
            AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.emphasized,
              switchOutCurve: AppMotion.exit,
              child: showSkip
                  ? TextButton(
                      key: const Key('onboarding_skip_btn'),
                      onPressed: onSkip,
                      style: authLinkStyle(color: AppColors.textSecondary),
                      child: const Text('Skip'),
                    )
                  : const SizedBox(height: 40),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page: a large photo card that drifts slower than the swipe (a gentle
/// parallax), then the title and body, which fade as the page leaves.
class _OnboardPageView extends StatelessWidget {
  final _OnboardPage page;
  final int index;
  final PageController controller;
  const _OnboardPageView({
    required this.page,
    required this.index,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // How far this page is from settled: 0 when centred, ±1 a page away.
        var delta = 0.0;
        if (controller.hasClients && controller.position.haveDimensions) {
          delta = (controller.page ?? index.toDouble()) - index;
        }
        final fade = (1 - delta.abs() * 1.6).clamp(0.0, 1.0);

        final text = Opacity(
          opacity: fade,
          child: Transform.translate(
            // Copy runs slightly ahead of the photo, so the two separate.
            offset: Offset(-delta * 28, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  page.title,
                  key: ValueKey('t-${page.title}'),
                  style: AppTextStyles.displayLg,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  page.body,
                  key: ValueKey('b-${page.title}'),
                  style: AppTextStyles.bodyLg,
                ),
              ],
            ),
          ),
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            const padding = EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.xs,
              AppSpacing.gutter,
              0,
            );
            // A short screen scrolls a fixed-height photo instead of
            // squeezing it, so the copy is never clipped.
            if (constraints.maxHeight < 440) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 200,
                      child: _PhotoCard(asset: page.image, delta: delta),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    text,
                  ],
                ),
              );
            }
            return Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _PhotoCard(asset: page.image, delta: delta),
                  ),
                  const SizedBox(height: AppSpacing.xxxl - AppSpacing.xs),
                  text,
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final String asset;

  /// This page's offset from settled, -1…1.
  final double delta;
  const _PhotoCard({required this.asset, required this.delta});

  /// How far the photo drifts against the swipe, as a share of card width.
  static const double _drift = 0.14;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xxl);
    return Transform.scale(
      scale: 1 - delta.abs().clamp(0.0, 1.0) * 0.04,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: radius,
          boxShadow: AppShadows.soft,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: LayoutBuilder(
            builder: (context, c) {
              // The photo is wider than the card by the drift on each side,
              // so shifting it never shows an edge.
              final w = c.maxWidth * (1 + _drift * 2);
              return OverflowBox(
                minWidth: w,
                maxWidth: w,
                child: Transform.translate(
                  offset: Offset(delta * c.maxWidth * _drift, 0),
                  child: Image.asset(
                    asset,
                    width: w,
                    height: c.maxHeight,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: AppColors.surfaceVariant),
                  ),
                ),
              );
            },
          ),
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
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  const _Footer({
    required this.index,
    required this.total,
    required this.isLast,
    required this.onNext,
    required this.onBack,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final steps = Row(
      key: const ValueKey('steps'),
      children: [
        AnimatedSize(
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          child: index > 0
              ? Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.md),
                  child: AppButton(
                    key: const Key('onboarding_back_btn'),
                    label: 'Back',
                    variant: AppButtonVariant.secondary,
                    fullWidth: false,
                    onTap: onBack,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(
          child: AppButton(
            key: const Key('onboarding_next_btn'),
            label: 'Next',
            trailingIcon: const Icon(Icons.arrow_forward_rounded),
            onTap: onNext,
          ),
        ),
      ],
    );

    final last = Column(
      key: const ValueKey('last'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          key: const Key('onboarding_get_started_btn'),
          label: 'Get started',
          onTap: onNext,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Browse as a guest, or sign in to track orders and save addresses.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySm,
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
            const SizedBox(width: AppSpacing.md),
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
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xxl,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _PageIndicator(index: index, total: total),
          ),
          const SizedBox(height: AppSpacing.xl),
          AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.emphasized,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.emphasized,
              switchOutCurve: AppMotion.exit,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.bottomCenter,
                children: [...previous, ?current],
              ),
              child: isLast ? last : steps,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dots, with the current page drawn as a short navy capsule.
class _PageIndicator extends StatelessWidget {
  final int index;
  final int total;
  const _PageIndicator({required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${index + 1} of $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: AppMotion.base,
              curve: AppMotion.emphasized,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
              height: 6,
              width: i == index ? 20 : 6,
              decoration: BoxDecoration(
                color: i == index ? AppColors.primary : AppColors.stroke,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
        ],
      ),
    );
  }
}
