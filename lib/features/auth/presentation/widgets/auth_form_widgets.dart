import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/auth_models.dart';

/// Inline error shown under an auth form.
class AuthErrorBanner extends StatelessWidget {
  final String message;
  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        message,
        style: AppTextStyles.bodySm.copyWith(
          color: AppColors.error,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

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
          child: Text(
            'or',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.textTertiary),
          ),
        ),
        const Expanded(child: Divider(height: 1)),
      ],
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
