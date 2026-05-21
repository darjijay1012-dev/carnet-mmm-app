import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  String _type = 'Home';
  bool _default = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Add New Address', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
              label: 'Save Address',
              onTap: () => Navigator.of(context).pop()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: const Color(0xFFDBE2EA),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _MiniMapPainter()),
                ),
                const Align(
                  alignment: Alignment.center,
                  child: Icon(Icons.location_on,
                      size: 32, color: AppColors.error),
                ),
                Positioned(
                  bottom: AppSpacing.md - 2,
                  right: AppSpacing.md - 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.gps_fixed_rounded,
                            size: 14, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          'Use Current Location',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Full Name',
            controller: TextEditingController(text: 'Salim Husain'),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
            label: 'Mobile Number',
            controller: TextEditingController(text: '+91 98765 43210'),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Pincode',
                  controller: TextEditingController(text: '389001'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  label: 'City',
                  controller: TextEditingController(text: 'Godhra'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
            label: 'Address Line 1',
            controller: TextEditingController(text: '12, Limdi Falia'),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
            label: 'Address Line 2 (Optional)',
            hint: 'Apartment, suite, etc.',
          ),
          const SizedBox(height: AppSpacing.md + 2),
          AppTextField(
            label: 'Landmark (Optional)',
            controller: TextEditingController(text: 'Near M.A. Art'),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2),
            child: Text(
              'Address Type',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Row(
            children: [
              for (final t in ['Home', 'Office', 'Other'])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: HhChip(
                    label: t,
                    variant: _type == t
                        ? HhChipVariant.active
                        : HhChipVariant.outline,
                    onTap: () => setState(() => _type = t),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _default = !_default),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _default ? AppColors.accent : AppColors.surface,
                      border: Border.all(
                        color: _default ? AppColors.accent : AppColors.stroke,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _default
                        ? const Icon(Icons.check_rounded,
                            size: 12, color: AppColors.textPrimary)
                        : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Text(
                  'Make this my default address',
                  style: AppTextStyles.labelMd.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.primary.withOpacity(0.08)
      ..strokeWidth = 1;
    const cell = 32.0;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final road = Paint()
      ..color = AppColors.primary.withOpacity(0.18)
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.55,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.7,
        size.width,
        size.height * 0.5,
      );
    canvas.drawPath(path, road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
