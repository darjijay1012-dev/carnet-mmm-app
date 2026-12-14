import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_status_badge.dart';
import '../../../../core/widgets/reveal.dart';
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
                      AppTextStyles.labelLg.copyWith(color: AppColors.error))),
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
    final count = addrAsync.valueOrNull?.length ?? 0;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: 'Saved addresses',
        subtitle: count == 0
            ? null
            : '$count saved address${count == 1 ? '' : 'es'}',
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
          label: 'Add address',
          fullWidth: false,
          size: AppButtonSize.medium,
          leadingIcon: const Icon(Icons.add_rounded),
          onTap: () => context.push(AppRoutes.addAddress),
        ),
        loading: (_) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.gutter,
          ),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 2,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, _) => HhShimmerBox(
            height: 168,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
        ),
        data: (addrs) => RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => ref.read(addressesProvider.notifier).refresh(),
          child: RevealScope(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                bottomPad + AppSpacing.xxl,
              ),
              children: [
                for (var i = 0; i < addrs.length; i++) ...[
                  Reveal(
                    index: math.min(i, 8),
                    child: _AddressCard(
                      key: Key('addresses_item_${i}_card'),
                      a: addrs[i],
                      index: i,
                      onDelete: () => _confirmDelete(context, ref, addrs[i]),
                      onSetDefault: () => _setDefault(context, ref, addrs[i]),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Reveal(
                  index: math.min(addrs.length, 8),
                  child: _AddNewCard(
                    key: const Key('addresses_add_new_btn'),
                    onTap: () => context.push(AppRoutes.addAddress),
                  ),
                ),
              ],
            ),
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

  IconData get _typeIcon => switch (a.type.toLowerCase()) {
        'home' => Icons.home_outlined,
        'office' || 'work' => Icons.work_outline_rounded,
        _ => Icons.place_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: EdgeInsets.zero,
      border: a.isDefault
          ? Border.all(color: AppColors.primary.withValues(alpha: 0.35))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md + 2,
              a.isDefault ? AppSpacing.lg : AppSpacing.xs,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      _TypeChip(icon: _typeIcon, label: a.type),
                      if (a.isDefault) ...[
                        const SizedBox(width: AppSpacing.sm),
                        const HhStatusBadge(
                          label: 'Default',
                          background: AppColors.accentSurface,
                          foreground: AppColors.accentDark,
                        ),
                      ],
                      const Spacer(),
                      if (!a.isDefault)
                        Semantics(
                          button: true,
                          label: 'Delete address',
                          child: HhIconButton(
                            key: Key('addresses_${index}_delete_btn'),
                            icon: Icons.delete_outline_rounded,
                            background: Colors.transparent,
                            color: AppColors.textTertiary,
                            onTap: onDelete,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: EdgeInsets.only(
                    right: a.isDefault ? 0 : AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: AppTextStyles.labelLg),
                      const SizedBox(height: 2),
                      Text(
                        a.phone,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _fullAddress,
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!a.isDefault)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: Key('addresses_${index}_set_default_btn'),
                  onTap: onSetDefault,
                  child: SizedBox(
                    height: 46,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.radio_button_unchecked_rounded,
                          size: 17,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Set as default',
                          style: AppTextStyles.labelLg.copyWith(
                            fontSize: 13.5,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Address type ("Home", "Office", "Other") with its glyph.
class _TypeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TypeChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md - 2),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Add new address", drawn as an empty slot with a dashed edge.
class _AddNewCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AddNewCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add new address',
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.98,
        child: CustomPaint(
          painter: const _DashedBorderPainter(
            color: AppColors.stroke,
            radius: AppRadius.xl,
          ),
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  'Add new address',
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  static const double _dash = 6;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.7),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + _dash, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d = end + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
