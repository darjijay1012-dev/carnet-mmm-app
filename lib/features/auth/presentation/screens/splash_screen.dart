import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_version.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../../../../core/widgets/carnet_logo.dart';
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
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image with dark navy overlay
          Image.asset(
            AppAssets.splashBg,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: AppColors.primary),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xE61C2951),
                  Color(0xF21C2951),
                  Color(0xFF1C2951),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.giant),
              child: Column(
                children: [
                  const Spacer(),
                  // The CM logo (same mark as the launcher icon and the native
                  // launch screen, so start-up reads as one continuous screen),
                  // then the wordmark: gold on navy, 40sp / 20sp.
                  const CarnetLogo(size: 104, ring: true)
                      .animate()
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1, 1),
                        duration: 500.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 350.ms),
                  const SizedBox(height: AppSpacing.lg),
                  const CarnetWordmark(size: 40, color: AppColors.accent)
                      .animate()
                      .scale(
                        begin: const Offset(0.6, 0.6),
                        end: const Offset(1, 1),
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      )
                      .fadeIn(duration: 400.ms),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.tagline,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.textOnPrimary.withOpacity(0.75),
                      letterSpacing: 0.3,
                    ),
                  ).animate().fadeIn(delay: 650.ms, duration: 500.ms),
                  const Spacer(),
                  const _ProgressBar()
                      .animate()
                      .fadeIn(delay: 900.ms, duration: 400.ms),
                  // On a slow network the first request can take a while.
                  // Without a word, the splash reads as a hung app, so say
                  // what is happening once the wait stops looking normal.
                  AnimatedOpacity(
                    opacity: _slowStart ? 1 : 0,
                    duration: const Duration(milliseconds: 400),
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: Text(
                        'Taking longer than usual…',
                        style: AppTextStyles.bodySm.copyWith(
                          fontSize: 12,
                          color: AppColors.textOnPrimary.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl + AppSpacing.xs),
                  Text(
                    'by ${AppStrings.businessName}',
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 11,
                      color: AppColors.textOnPrimary.withOpacity(0.45),
                    ),
                  ).animate().fadeIn(delay: 1100.ms, duration: 400.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 3,
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOut,
        builder: (_, value, __) {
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
