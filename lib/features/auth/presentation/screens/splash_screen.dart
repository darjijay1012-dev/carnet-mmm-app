import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_version.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../app_config/presentation/providers/app_config_provider.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// Set once the wait stops looking like a normal launch. Render's free tier
  /// sleeps, and the first request after that takes 20–50s — long enough that
  /// a silent splash reads as a hung app.
  bool _slowStart = false;
  Timer? _slowTimer;
  String? _appVersion;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _slowStart = true);
    });
    _bootstrap();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    // App config is fetched in parallel and is best-effort; we proceed even if
    // it errors so the user is never blocked from the auth flow by a network
    // hiccup on the public /v1/config endpoint.
    final futures = <Future<void>>[
      ref.read(authProvider.notifier).bootstrap(),
      ref
          .read(appConfigProvider.future)
          .then<void>((_) {}, onError: (_) {}),
      Future<void>.delayed(const Duration(milliseconds: 2000)),
      // Installed version, for the force-update check. Best-effort too.
      PackageInfo.fromPlatform()
          .then<void>((i) => _appVersion = i.version, onError: (_) {}),
    ];
    await Future.wait(futures);
    _slowTimer?.cancel();
    if (!mounted) return;
    _route();
  }

  void _route() {
    if (!mounted) return;
    final onboarded = ref.read(onboardingProvider).isCompleted;
    final cfg = ref.read(appConfigProvider).valueOrNull;
    // Admin force update: only builds older than `minSupportedVersion` are
    // blocked, so turning the flag on can never lock out the current build.
    final version = _appVersion;
    if (cfg != null &&
        cfg.forceUpdate &&
        version != null &&
        isVersionBelow(version, cfg.minSupportedVersion)) {
      context.go(AppRoutes.updateRequired);
      return;
    }
    if (cfg?.maintenance.active == true) {
      context.go(
          '${AppRoutes.error}?message=${Uri.encodeQueryComponent(cfg!.maintenance.message ?? 'Service is under maintenance')}');
      return;
    }
    // Guest-first: first launch shows onboarding, every other launch goes
    // straight to home regardless of auth state. Protected screens (orders,
    // profile, checkout) trigger the auth-intercept bottom sheet via the
    // GoRouter redirect — see app_router.dart.
    if (!onboarded) {
      context.go(AppRoutes.onboarding);
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    const onNavy = AppColors.textOnPrimary;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(child: RuledPaper(spacing: 34)),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                    vertical: AppSpacing.giant,
                  ),
                  child: Column(
                    children: [
                      const Spacer(),
                      // Wordmark only (no icon): "Carnet" SemiBold + "MMM"
                      // Regular, gold on the navy splash. 40sp / 20sp per
                      // brand spec.
                      const CarnetWordmark(size: 40, color: AppColors.accent)
                          .animate()
                          .fadeIn(duration: 700.ms, curve: AppMotion.emphasized)
                          .scale(
                            begin: const Offset(0.94, 0.94),
                            end: const Offset(1, 1),
                            duration: 900.ms,
                            curve: AppMotion.emphasized,
                          ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.tagline,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: onNavy.withValues(alpha: 0.7),
                          letterSpacing: 0.2,
                        ),
                      )
                          .animate()
                          .fadeIn(
                            delay: 380.ms,
                            duration: 600.ms,
                            curve: AppMotion.emphasized,
                          )
                          .moveY(
                            begin: 6,
                            end: 0,
                            delay: 380.ms,
                            duration: 600.ms,
                            curve: AppMotion.emphasized,
                          ),
                      const Spacer(),
                      const _ProgressHairline()
                          .animate()
                          .fadeIn(delay: 700.ms, duration: 400.ms),
                      // A free Render instance sleeps; the first request after
                      // that can take 20–50s. Without a word, the splash reads
                      // as a hung app, so say what is happening once the wait
                      // stops looking like a normal launch.
                      AnimatedOpacity(
                        opacity: _slowStart ? 1 : 0,
                        duration: AppMotion.slow,
                        curve: AppMotion.emphasized,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.md),
                          child: Text(
                            'Waking things up…',
                            style: AppTextStyles.bodySm.copyWith(
                              color: onNavy.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        'by ${AppStrings.businessName}'.toUpperCase(),
                        style: AppTextStyles.eyebrow.copyWith(
                          color: onNavy.withValues(alpha: 0.4),
                        ),
                      ).animate().fadeIn(delay: 900.ms, duration: 500.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A thin gold rule that draws itself across while the app starts — the
/// notebook's margin line, turned on its side.
class _ProgressHairline extends StatelessWidget {
  const _ProgressHairline();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 2,
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOutCubic,
        builder: (_, value, _) {
          return Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
