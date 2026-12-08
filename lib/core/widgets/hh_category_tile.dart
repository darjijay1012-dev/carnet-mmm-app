import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class HhCategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color tint;
  final double size;
  final VoidCallback? onTap;

  const HhCategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.tint,
    this.size = 72,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 8,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A1C2951),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.primary, size: 30),
              ),
              const SizedBox(height: 6),
              // Two lines of 10.5sp at 1.2 line height need ~25.2px; at 24px
              // the second line ("Stationery", "Supplies") lost its descenders.
              // 28px still fits the 110px rail (72 + 6 + 28 = 106).
              SizedBox(
                height: 28,
                child: Text(
                  label,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 10.5,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
