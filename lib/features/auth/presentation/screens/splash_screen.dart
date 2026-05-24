import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../app_config/presentation/providers/app_config_provider.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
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
    ];
    await Future.wait(futures);
    if (!mounted) return;
    _route();
  }

  void _route() {
    if (!mounted) return;
    final auth = ref.read(authProvider);
    final onboarded = ref.read(onboardingProvider).isCompleted;
    final cfg = ref.read(appConfigProvider).valueOrNull;
    if (cfg?.maintenance.active == true) {
      // Maintenance: surface message via error screen.
      context.go(
          '${AppRoutes.error}?message=${Uri.encodeQueryComponent(cfg!.maintenance.message ?? 'Service is under maintenance')}');
      return;
    }
    if (!onboarded) {
      context.go(AppRoutes.onboarding);
    } else if (!auth.isAuthenticated) {
      context.go(AppRoutes.phoneEntry);
    } else if (!auth.isProfileComplete) {
      context.go(AppRoutes.profileSetup);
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
                  const _Logo(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    AppStrings.appName,
                    style: AppTextStyles.displayXl.copyWith(
                      color: AppColors.textOnPrimary,
                      letterSpacing: -0.5,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 350.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.2,
                        end: 0,
                        delay: 350.ms,
                        duration: 500.ms,
                      ),
                  const SizedBox(height: AppSpacing.xs),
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

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.4),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'H',
        style: AppTextStyles.displayXl.copyWith(
          fontSize: 44,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          letterSpacing: -1.5,
        ),
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: 600.ms,
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: 400.ms);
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
