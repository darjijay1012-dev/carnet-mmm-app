import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

class RateAppDialog extends StatefulWidget {
  const RateAppDialog({super.key});

  @override
  State<RateAppDialog> createState() => _RateAppDialogState();

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const RateAppDialog(),
    );
  }
}

class _RateAppDialogState extends State<RateAppDialog> {
  int _rating = 4;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text('H',
                    style: AppTextStyles.displayMd.copyWith(
                      fontSize: 30,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    )),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Enjoying Huseni Hub?',
                  style: AppTextStyles.displayMd
                      .copyWith(fontSize: 20, letterSpacing: -0.3)),
              const SizedBox(height: 6),
              Text(
                'Rate us and help others discover us!',
                style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    GestureDetector(
                      onTap: () => setState(() => _rating = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          Icons.star_rounded,
                          size: 36,
                          color: i <= _rating
                              ? AppColors.accent
                              : AppColors.divider,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                  label: '',
                  hint: 'Tell us what we can improve',
                  maxLines: 3),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                  label: 'Submit Rating',
                  onTap: () => Navigator.of(context).pop()),
              const SizedBox(height: AppSpacing.md - 2),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Maybe Later',
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
