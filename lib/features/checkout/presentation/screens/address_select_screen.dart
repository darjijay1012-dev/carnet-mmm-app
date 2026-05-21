import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_checkout_stepper.dart';

class _Addr {
  final String type;
  final String name;
  final String phone;
  final String addr;
  final String est;
  final bool selected;
  const _Addr({
    required this.type,
    required this.name,
    required this.phone,
    required this.addr,
    required this.est,
    this.selected = false,
  });
}

class AddressSelectScreen extends StatefulWidget {
  const AddressSelectScreen({super.key});

  @override
  State<AddressSelectScreen> createState() => _AddressSelectScreenState();
}

class _AddressSelectScreenState extends State<AddressSelectScreen> {
  int _selected = 0;

  static const _addrs = [
    _Addr(
      type: 'Home',
      name: 'Salim Husain',
      phone: '+91 98765 43210',
      addr: '12, Limdi Falia, Near M.A. Art, Godhra – 389001, Gujarat',
      est: 'Delivers Tomorrow',
    ),
    _Addr(
      type: 'Office',
      name: 'Salim Husain',
      phone: '+91 98765 43210',
      addr:
          'Shop 4, Pinjarwad M.G. Road, Nichawas Bazar, Godhra – 389001, Gujarat',
      est: 'Delivers in 2 days',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Select Delivery Address', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            label: 'Deliver to Selected Address',
            onTap: () => context.push(AppRoutes.payment),
          ),
        ),
      ),
      body: Column(
        children: [
          const HhCheckoutStepper(activeIndex: 0),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                for (var i = 0; i < _addrs.length; i++) ...[
                  _AddressTile(
                    a: _addrs[i],
                    selected: i == _selected,
                    onTap: () => setState(() => _selected = i),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                ],
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () => context.push(AppRoutes.addAddress),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md + 2),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                            style: BorderStyle.solid),
                        borderRadius:
                            BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_rounded,
                              size: 20, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Add New Address',
                            style: AppTextStyles.labelLg.copyWith(
                              fontSize: 14,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  final _Addr a;
  final bool selected;
  final VoidCallback onTap;
  const _AddressTile({
    required this.a,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      onTap: onTap,
      border: selected
          ? const Border(left: BorderSide(color: AppColors.primary, width: 3))
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.stroke,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2, vertical: 3),
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.primary : AppColors.surfaceVariant,
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        a.type,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 10,
                          color: selected
                              ? AppColors.textOnPrimary
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.successSurface,
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_shipping_outlined,
                              size: 10, color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(
                            a.est,
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 10,
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                          text: a.name,
                          style: AppTextStyles.labelMd
                              .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                      TextSpan(
                          text: '   •  ${a.phone}',
                          style: AppTextStyles.bodyMd
                              .copyWith(fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(a.addr,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      height: 1.5,
                    )),
                const SizedBox(height: AppSpacing.sm + 2),
                Row(
                  children: [
                    Text('Edit',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        )),
                    const SizedBox(width: AppSpacing.lg),
                    Text('Delete',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 12,
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
