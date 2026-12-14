import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/glass.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import 'order_ui.dart';

/// Opens the cancel sheet for [o] and performs the cancel. Shared by Order
/// Details and Track Shipment, so the customer can cancel from whichever
/// screen they landed on (both refresh after a successful cancel).
Future<void> showCancelOrderSheet(
  BuildContext context,
  WidgetRef ref,
  OrderDetail o,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => CancelOrderModal(
      order: o,
      onConfirm: (reason, notes) async {
        final res = await ref
            .read(ordersRepositoryProvider)
            .cancel(o.id, reason: reason, notes: notes);
        if (!ctx.mounted) return;
        res.fold(
          (f) => ScaffoldMessenger.of(
            ctx,
          ).showSnackBar(SnackBar(content: Text(f.message))),
          (_) {
            Navigator.of(ctx).pop();
            // Reload this order (hides Cancel) and the kept-alive list.
            ref.invalidate(orderDetailPollingProvider(o.id));
            ref.invalidate(ordersListProvider);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Order cancelled')));
          },
        );
      },
    ),
  );
}

class CancelOrderModal extends StatefulWidget {
  final OrderDetail order;
  final Future<void> Function(String reason, String? notes) onConfirm;

  const CancelOrderModal({
    super.key,
    required this.order,
    required this.onConfirm,
  });

  @override
  State<CancelOrderModal> createState() => _CancelOrderModalState();
}

class _CancelOrderModalState extends State<CancelOrderModal> {
  static const _reasons = [
    'Ordered by mistake',
    'Found a better price elsewhere',
    'Delivery time too long',
    'No longer need it',
    'Other',
  ];

  String _reason = _reasons.first;
  bool _busy = false;
  final TextEditingController _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    await widget.onConfirm(
      _reason,
      _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final count = order.items.length;
    final media = MediaQuery.of(context);
    return Padding(
      // Lift the sheet above the keyboard while the notes field is focused.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.xl + media.padding.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cancel this order?', style: AppTextStyles.titleLg),
                      const SizedBox(height: 4),
                      Text(
                        "This can't be undone.",
                        style: AppTextStyles.bodyMd,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Row(
                          children: [
                            OrderThumbStack(
                              images: [
                                for (final it in order.items) it.thumbnail,
                              ],
                              count: count,
                              size: 44,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order #${order.orderNumber}',
                                    style: AppTextStyles.labelLg,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$count ${count == 1 ? 'item' : 'items'}',
                                    style: AppTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              CurrencyFormatter.format(order.total),
                              style: AppTextStyles.priceMd,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 4,
                          bottom: AppSpacing.sm,
                        ),
                        child: Text(
                          'WHY ARE YOU CANCELLING?',
                          style: AppTextStyles.eyebrow,
                        ),
                      ),
                      ChoiceGroup(
                        options: _reasons,
                        selected: _reason,
                        onSelect: (r) => setState(() => _reason = r),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Notes (optional)',
                        hint: 'Anything we should know?',
                        controller: _notes,
                        maxLines: 3,
                        textInputAction: TextInputAction.newline,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppButton(
                        label: 'Cancel order',
                        variant: AppButtonVariant.destructive,
                        isLoading: _busy,
                        onTap: _busy ? null : _submit,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: 'Keep order',
                        variant: AppButtonVariant.secondary,
                        onTap: _busy ? null : () => Navigator.of(context).pop(),
                      ),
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
