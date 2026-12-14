import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/auth_models.dart';

/// Layout shared by the full-screen auth forms (sign in, sign up, code,
/// profile setup): a scrolling column of content and the primary action
/// pinned to the bottom. The action lives in the body rather than in
/// [Scaffold.bottomNavigationBar], so when the keyboard opens the body
/// shrinks and the button rides just above it — the customer never has to
/// dismiss the keyboard to continue.
class AuthFormLayout extends StatelessWidget {
  /// The form content, top to bottom. Each piece eases in, staggered.
  final List<Widget> content;

  /// The primary action (an [AppButton]).
  final Widget action;

  /// Optional quiet line under the action ("New here? Create an account").
  final Widget? footer;

  const AuthFormLayout({
    super.key,
    required this.content,
    required this.action,
    this.footer,
  });

  /// Forms stay a comfortable reading width on tablets.
  static const double maxWidth = 480;

  @override
  Widget build(BuildContext context) {
    Widget constrain(Widget child) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.xxl,
            ),
            child: constrain(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < content.length; i++)
                    AuthEntrance(index: i, child: content[i]),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              0,
            ),
            child: constrain(
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [action, ?footer],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Big page title with a one-line subtitle — how every auth form opens.
class AuthHeader extends StatelessWidget {
  final String title;

  /// Plain subtitle text. Ignored when [subtitleSpan] is given.
  final String? subtitle;

  /// Rich subtitle, for copy with an emphasised part (a masked email).
  final InlineSpan? subtitleSpan;

  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleSpan,
  });

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null || subtitleSpan != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.displayLg),
        if (hasSubtitle) ...[
          const SizedBox(height: AppSpacing.sm),
          Text.rich(
            subtitleSpan ?? TextSpan(text: subtitle),
            style: AppTextStyles.bodyMd,
          ),
        ],
      ],
    );
  }
}

/// Small reassurance line under a field: a glyph and one short sentence.
class AuthTrustLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const AuthTrustLine({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textTertiary),
          const SizedBox(width: AppSpacing.sm - 2),
          Expanded(child: Text(text, style: AppTextStyles.bodySm)),
        ],
      ),
    );
  }
}

/// Inline error shown under an auth form.
class AuthErrorBanner extends StatelessWidget {
  final String message;
  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              size: 17,
              color: AppColors.error,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMd.copyWith(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Takes no space while [message] is null, then eases an [AuthErrorBanner]
/// in (and back out once the customer starts correcting).
class AuthErrorSlot extends StatelessWidget {
  final String? message;
  final EdgeInsets padding;
  const AuthErrorSlot({
    super.key,
    required this.message,
    this.padding = const EdgeInsets.only(top: AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.base,
      curve: AppMotion.emphasized,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.base,
        switchInCurve: AppMotion.emphasized,
        switchOutCurve: AppMotion.exit,
        child: message == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey(message),
                padding: padding,
                child: AuthErrorBanner(message: message!),
              ),
      ),
    );
  }
}

/// Style for the quiet text links on auth screens ("Create an account",
/// "Continue as guest", "Resend code"). Gold-dark by default, like the app's
/// other "See all"-style links; pass [color] for a neutral link.
ButtonStyle authLinkStyle({Color color = AppColors.accentDark}) =>
    TextButton.styleFrom(
      foregroundColor: color,
      textStyle: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

/// "or" divider between the primary action and an alternative.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('or', style: AppTextStyles.bodySm),
        ),
        const Expanded(child: Divider(height: 1)),
      ],
    );
  }
}

/// One-shot fade-and-rise entrance, staggered by [index].
///
/// Unlike `Reveal`, its widget structure never changes once the entrance has
/// played, so stateful children — text fields, the code boxes — keep their
/// focus and contents when the form rebuilds.
class AuthEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  const AuthEntrance({super.key, required this.child, this.index = 0});

  @override
  State<AuthEntrance> createState() => _AuthEntranceState();
}

class _AuthEntranceState extends State<AuthEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final delay = AppMotion.staggerFor(widget.index);
    final total = delay + AppMotion.slow;
    _controller = AnimationController(vsync: this, duration: total);
    _t = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.emphasized,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _t.value) * 16),
          child: child,
        ),
      ),
    );
  }
}

/// Everything that has to happen once any sign-in flow succeeds — email code
/// sign-in or signup verification — so they behave the same: fold the on-device guest cart into the account (items added
/// while browsing anonymously survive sign-in), leave the auth screens, and
/// say who is signed in.
Future<void> finishSignIn(
  BuildContext context,
  WidgetRef ref,
  AuthResult result, {
  String? message,
}) async {
  await ref.read(cartProvider.notifier).mergeFromGuest();
  if (!context.mounted) return;
  context.go(AppRoutes.home);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message ??
              (result.isNewUser
                  ? 'Welcome to Carnet MMM!'
                  : 'Signed in as ${result.user.email}'),
        ),
      ),
    );
}
