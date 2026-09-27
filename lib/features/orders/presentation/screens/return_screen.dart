import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';

class ReturnScreen extends ConsumerStatefulWidget {
  final String orderId;
  const ReturnScreen({super.key, required this.orderId});

  @override
  ConsumerState<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends ConsumerState<ReturnScreen> {
  static const _reasons = [
    'Damaged on arrival',
    'Wrong item delivered',
    'Item defective',
    'Not as described',
    'No longer needed',
  ];

  /// Selected order-line ids (not product ids — the backend matches returns
  /// against `orderItemId`).
  final Set<String> _selectedItems = {};
  String _reason = _reasons.first;
  final TextEditingController _notes = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one item to return')),
      );
      return;
    }
    final order = ref.read(orderDetailProvider(widget.orderId)).valueOrNull;
    if (order == null) return;
    final lines = [
      for (final it in order.items)
        if (_selectedItems.contains(it.id)) ReturnLine(it.id, it.qty),
    ];
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    final res = await ref
        .read(ordersRepositoryProvider)
        .requestReturn(
          widget.orderId,
          reason: _reason,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          items: lines,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    res.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        // The order moves to "Return Requested"; refresh every view of it.
        ref.invalidate(orderDetailProvider(widget.orderId));
        ref.invalidate(orderDetailPollingProvider(widget.orderId));
        ref.invalidate(ordersListProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Return request submitted. We will update you shortly.',
            ),
          ),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Request Return', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            key: const Key('return_submit_btn'),
            label: _submitting ? 'Submitting…' : 'Submit Return Request',
            onTap: _submitting ? null : _submit,
          ),
        ),
      ),
      body: AsyncStateView<OrderDetail>(
        value: orderAsync,
        onRetry: () =>
            ref.read(orderDetailProvider(widget.orderId).notifier).refresh(),
        data: (order) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.accentSurface,
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'You can request a return within ',
                          ),
                          TextSpan(
                            text: '7 days',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(
                            text:
                                ' of delivery. The item must be unused and in original packaging.',
                          ),
                        ],
                        style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Select Items to Return',
              style: AppTextStyles.titleMd.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            for (var ri = 0; ri < order.items.length; ri++) ...[
              _ReturnItemTile(
                key: Key('return_item_${ri}_checkbox'),
                item: order.items[ri],
                selected: _selectedItems.contains(order.items[ri].id),
                onToggle: () {
                  setState(() {
                    final id = order.items[ri].id;
                    if (_selectedItems.contains(id)) {
                      _selectedItems.remove(id);
                    } else {
                      _selectedItems.add(id);
                    }
                  });
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'Reason for Return',
              style: AppTextStyles.titleMd.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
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
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              key: const Key('return_notes_field'),
              label: 'Additional Notes',
              hint: 'Tell us what happened…',
              controller: _notes,
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReturnItemTile extends StatelessWidget {
  final OrderItemLine item;
  final bool selected;
  final VoidCallback onToggle;
  const _ReturnItemTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onToggle,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.surface,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.stroke,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: selected
                ? const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: AppColors.textOnPrimary,
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          HhProductPlaceholder(
            label: item.brand ?? 'ITEM',
            imageUrl: item.thumbnail,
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
                  item.name,
                  style: AppTextStyles.labelMd.copyWith(fontSize: 12),
                ),
                Text(
                  'Qty: ${item.qty} · ${CurrencyFormatter.format(item.lineTotal)}',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
