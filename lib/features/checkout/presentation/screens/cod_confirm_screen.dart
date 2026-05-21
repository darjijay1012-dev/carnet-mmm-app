import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class CodConfirmScreen extends StatefulWidget {
  const CodConfirmScreen({super.key});

  @override
  State<CodConfirmScreen> createState() => _CodConfirmScreenState();
}

class _CodConfirmScreenState extends State<CodConfirmScreen> {
  bool _agreed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Confirm COD Order', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: 'Confirm Order',
                onTap: _agreed
                    ? () => context.go(AppRoutes.confirmation)
                    : null,
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(Icons.inventory_2_outlined,
                      size: 26, color: AppColors.accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CASH ON DELIVERY',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 11,
                          color: AppColors.textOnPrimary.withOpacity(0.65),
                          letterSpacing: 0.6,
                        )),
                    const SizedBox(height: 2),
                    Text('₹615 due at delivery',
                        style: AppTextStyles.displayMd.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HhCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Before You Confirm',
                    style: AppTextStyles.titleMd.copyWith(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.sm + 2),
                for (final t in [
                  'Keep ₹615 ready in cash at delivery',
                  'Our agent will collect cash on arrival',
                  'No partial payments — exact amount only',
                  'You can refuse the order at the door if anything is wrong',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.successSurface,
                          ),
                          child: const Icon(Icons.check_rounded,
                              size: 12, color: AppColors.success),
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Expanded(
                          child: Text(t,
                              style: AppTextStyles.bodyMd
                                  .copyWith(fontSize: 13, height: 1.5)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: () => setState(() => _agreed = !_agreed),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border:
                    Border.all(color: AppColors.primary, width: 1.5),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color:
                          _agreed ? AppColors.primary : AppColors.surface,
                      border:
                          Border.all(color: AppColors.primary, width: 1.5),
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: _agreed
                        ? const Icon(Icons.check_rounded,
                            size: 14, color: AppColors.textOnPrimary)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Text(
                    'I agree to pay ₹615 on delivery',
                    style: AppTextStyles.labelMd.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
