import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class TimelineStep {
  final String label;
  final String date;
  final bool done;
  final bool active;
  final bool upcoming;
  const TimelineStep({
    required this.label,
    required this.date,
    this.done = false,
    this.active = false,
    this.upcoming = false,
  });
}

class HhTimeline extends StatelessWidget {
  final List<TimelineStep> steps;
  const HhTimeline({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: steps[i].done
                            ? AppColors.primary
                            : steps[i].active
                            ? AppColors.accent
                            : AppColors.surface,
                        border: steps[i].upcoming
                            ? Border.all(color: AppColors.stroke, width: 2)
                            : null,
                        boxShadow: steps[i].active
                            ? [
                                BoxShadow(
                                  color: AppColors.accent.withOpacity(0.2),
                                  blurRadius: 0,
                                  spreadRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                      child: steps[i].done
                          ? const Icon(
                              Icons.check_rounded,
                              size: 12,
                              color: AppColors.textOnPrimary,
                            )
                          : steps[i].active
                          ? Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            )
                          : null,
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: steps[i].done
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? 18 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label,
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            fontWeight: steps[i].active || steps[i].done
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: steps[i].upcoming
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].date,
                          style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
