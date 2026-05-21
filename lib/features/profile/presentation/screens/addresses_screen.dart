import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class _Addr {
  final String type;
  final String name;
  final String phone;
  final String addr;
  final bool isDefault;
  const _Addr({
    required this.type,
    required this.name,
    required this.phone,
    required this.addr,
    this.isDefault = false,
  });
}

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  static const _addrs = [
    _Addr(
      type: 'Home',
      name: 'Salim Husain',
      phone: '+91 98765 43210',
      addr: '12, Limdi Falia, Near M.A. Art, Godhra – 389001, Gujarat',
      isDefault: true,
    ),
    _Addr(
      type: 'Office',
      name: 'Salim Husain',
      phone: '+91 98765 43210',
      addr:
          'Shop 4, Pinjarwad M.G. Road, Nichawas Bazar, Godhra – 389001, Gujarat',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('My Addresses', style: AppTextStyles.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('You have ${_addrs.length} saved addresses',
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
          const SizedBox(height: AppSpacing.md),
          for (final a in _addrs) ...[
            _AddressCard(a: a),
            const SizedBox(height: AppSpacing.sm + 2),
          ],
          InkWell(
            onTap: () => context.push(AppRoutes.addAddress),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 1.5),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_rounded,
                      size: 20, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Text('Add New Address',
                      style: AppTextStyles.labelLg.copyWith(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final _Addr a;
  const _AddressCard({required this.a});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(a.type,
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 10,
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    )),
              ),
              if (a.isDefault) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 10, color: AppColors.accent),
                      const SizedBox(width: 3),
                      Text('Default',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 10,
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(a.name,
              style: AppTextStyles.labelMd
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(a.phone,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 12)),
          const SizedBox(height: 6),
          Text(a.addr,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5)),
          const SizedBox(height: AppSpacing.md - 2),
          Row(
            children: [
              Expanded(child: _MiniBtn(label: 'Edit', icon: Icons.edit_outlined, bg: AppColors.background, color: AppColors.textPrimary)),
              if (!a.isDefault) ...[
                const SizedBox(width: 6),
                Expanded(child: _MiniBtn(label: 'Delete', icon: Icons.delete_outline_rounded, bg: AppColors.errorSurface, color: AppColors.error)),
                const SizedBox(width: 6),
                Expanded(child: _MiniBtn(label: 'Set Default', bg: AppColors.accentSurface, color: AppColors.accent)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBtn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color bg;
  final Color color;
  const _MiniBtn({
    required this.label,
    this.icon,
    required this.bg,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}
