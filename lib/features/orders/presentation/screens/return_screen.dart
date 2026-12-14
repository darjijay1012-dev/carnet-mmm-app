import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_ui.dart';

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
    final orderNumber = orderAsync.valueOrNull?.orderNumber;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: HhAppBar(
        title: 'Request a return',
        subtitle: orderNumber == null ? null : 'Order #$orderNumber',
      ),
      bottomNavigationBar: HhStickyBar(
        child: AppButton(
          key: const Key('return_submit_btn'),
          label: 'Submit return request',
          isLoading: _submitting,
          onTap: _submitting ? null : _submit,
        ),
      ),
      body: AsyncStateView<OrderDetail>(
        value: orderAsync,
        onRetry: () =>
            ref.read(orderDetailProvider(widget.orderId).notifier).refresh(),
        data: (order) => Builder(
          // Inside the Scaffold body the bottom padding includes the bar.
          builder: (context) => RevealScope(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.xs,
                AppSpacing.gutter,
                MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
              ),
              children: [
                const Reveal(child: _PolicyNote()),
                Reveal(
                  index: 1,
                  child: _SectionTitle(
                    'Items to return',
                    trailing: _selectedItems.isEmpty
                        ? null
                        : '${_selectedItems.length} of ${order.items.length} selected',
                  ),
                ),
                for (var ri = 0; ri < order.items.length; ri++) ...[
                  if (ri > 0) const SizedBox(height: AppSpacing.sm + 2),
                  Reveal(
                    index: 2 + ri,
                    child: _ReturnItemTile(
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
                  ),
                ],
                const _SectionTitle('Reason for return'),
                ChoiceGroup(
                  options: _reasons,
                  selected: _reason,
                  onSelect: (r) => setState(() => _reason = r),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  key: const Key('return_notes_field'),
                  label: 'Additional notes (optional)',
                  hint: 'Tell us what happened…',
                  controller: _notes,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final String? trailing;
  const _SectionTitle(this.text, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        4,
        AppSpacing.xxxl - 4,
        0,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.titleLg.copyWith(fontSize: 17),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// The return window and condition, as a quiet gold-tinted note.
class _PolicyNote extends StatelessWidget {
  const _PolicyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: AppColors.accentSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.accentDark,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'You can request a return within '),
                  TextSpan(
                    text: '7 days',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const TextSpan(
                    text:
                        ' of delivery. The item must be unused and in original packaging.',
                  ),
                ],
              ),
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// An order line as a selectable white card: navy edge, tint and check when
/// it is part of the return.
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
    final radius = BorderRadius.circular(AppRadius.xl);
    final variant = item.variantLabel;
    return Semantics(
      checked: selected,
      button: true,
      label: item.name,
      child: PressableScale(
        pressedScale: 0.985,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(
                    AppColors.primarySurface.withValues(alpha: 0.5),
                    AppColors.surface,
                  )
                : AppColors.surface,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onToggle,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md + 2),
                child: Row(
                  children: [
                    ChoiceMark(selected: selected, multi: true),
                    const SizedBox(width: AppSpacing.md + 2),
                    Container(
                      width: 52,
                      height: 52,
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: HhProductPlaceholder(
                        label: item.brand ?? 'Item',
                        imageUrl: item.thumbnail,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: AppTextStyles.labelLg,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              if (variant != null && variant.isNotEmpty)
                                variant,
                              'Qty ${item.qty}',
                              CurrencyFormatter.format(item.lineTotal),
                            ].join('  ·  '),
                            style: AppTextStyles.bodySm,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
