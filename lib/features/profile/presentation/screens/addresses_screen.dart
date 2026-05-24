import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../domain/address_models.dart';
import '../providers/address_provider.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Address a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this address?'),
        content: Text(
            '"${a.line1}, ${a.city}" will be removed from your saved addresses.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text('Delete',
                  style:
                      AppTextStyles.labelMd.copyWith(color: AppColors.error))),
        ],
      ),
    );
    if (ok != true) return;
    final res = await ref.read(addressesProvider.notifier).remove(a.id);
    if (!context.mounted) return;
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address removed')),
      ),
    );
  }

  Future<void> _setDefault(
      BuildContext context, WidgetRef ref, Address a) async {
    final res = await ref.read(addressesProvider.notifier).setDefault(a.id);
    if (!context.mounted) return;
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addrAsync = ref.watch(addressesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('My Addresses', style: AppTextStyles.titleLg),
      ),
      body: AsyncStateView<List<Address>>(
        value: addrAsync,
        onRetry: () => ref.read(addressesProvider.notifier).refresh(),
        isEmpty: (l) => l.isEmpty,
        emptyIcon: Icons.location_off_outlined,
        emptyTitle: 'No saved addresses',
        emptyMessage:
            'Add an address to speed up checkout next time you order.',
        emptyAction: AppButton(
          label: 'Add Address',
          fullWidth: false,
          onTap: () => context.push(AppRoutes.addAddress),
        ),
        loading: (_) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 2,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, __) => const HhShimmerBox(height: 180),
        ),
        data: (addrs) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(addressesProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text('You have ${addrs.length} saved address${addrs.length == 1 ? '' : 'es'}',
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < addrs.length; i++) ...[
                _AddressCard(
                  key: Key('addresses_item_${i}_card'),
                  a: addrs[i],
                  index: i,
                  onDelete: () => _confirmDelete(context, ref, addrs[i]),
                  onSetDefault: () => _setDefault(context, ref, addrs[i]),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
              ],
              InkWell(
                key: const Key('addresses_add_new_btn'),
                onTap: () => context.push(AppRoutes.addAddress),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    border:
                        Border.all(color: AppColors.primary, width: 1.5),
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
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address a;
  final int index;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;
  const _AddressCard({
    super.key,
    required this.a,
    required this.index,
    required this.onDelete,
    required this.onSetDefault,
  });

  String get _fullAddress => [
        a.line1,
        if (a.line2 != null && a.line2!.isNotEmpty) a.line2,
        if (a.landmark != null && a.landmark!.isNotEmpty) 'Near ${a.landmark}',
        '${a.city} – ${a.pincode}',
        a.state,
      ].whereType<String>().where((e) => e.isNotEmpty).join(', ');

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
          Text(a.phone, style: AppTextStyles.bodyMd.copyWith(fontSize: 12)),
          const SizedBox(height: 6),
          Text(_fullAddress,
              style:
                  AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5)),
          const SizedBox(height: AppSpacing.md - 2),
          Row(
            children: [
              if (!a.isDefault) ...[
                Expanded(
                  child: _MiniBtn(
                    key: Key('addresses_${index}_delete_btn'),
                    label: 'Delete',
                    icon: Icons.delete_outline_rounded,
                    bg: AppColors.errorSurface,
                    color: AppColors.error,
                    onTap: onDelete,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _MiniBtn(
                    key: Key('addresses_${index}_set_default_btn'),
                    label: 'Set Default',
                    bg: AppColors.accentSurface,
                    color: AppColors.accent,
                    onTap: onSetDefault,
                  ),
                ),
              ] else
                Expanded(
                  child: Text(
                    'This is your default delivery address.',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                  ),
                ),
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
  final VoidCallback onTap;
  const _MiniBtn({
    super.key,
    required this.label,
    required this.bg,
    required this.color,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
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
      ),
    );
  }
}
