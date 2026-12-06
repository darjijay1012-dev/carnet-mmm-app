import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';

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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.stroke,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.errorSurface,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              size: 28,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Cancel Order?',
            style: AppTextStyles.displayMd.copyWith(
              fontSize: 20,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This action cannot be undone.',
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
          ),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            color: AppColors.background,
            shadow: const [],
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                HhProductPlaceholder(
                  label: widget.order.items.isNotEmpty
                      ? (widget.order.items.first.brand ?? 'ITEM')
                      : 'ORDER',
                  imageUrl: widget.order.items.isNotEmpty
                      ? widget.order.items.first.thumbnail
                      : null,
                  width: 48,
                  height: 48,
                  labelFontSize: 7,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${widget.order.orderNumber}',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.order.items.length} items · ${CurrencyFormatter.format(widget.order.total)}',
                        style: AppTextStyles.labelMd.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Why are you cancelling?',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            value: _reason,
            items: [
              for (final r in _reasons)
                DropdownMenuItem(value: r, child: Text(r)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _reason = v);
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(
                  color: AppColors.divider,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: AppColors.surface,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Additional notes (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(
                  color: AppColors.divider,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: AppColors.surface,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: _busy ? 'Cancelling…' : 'Confirm Cancellation',
            variant: AppButtonVariant.destructive,
            onTap: _busy ? null : _submit,
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(
              'Keep Order',
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
