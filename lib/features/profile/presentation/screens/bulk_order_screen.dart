import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bulk_requests/domain/bulk_request_draft.dart';
import '../../../bulk_requests/presentation/providers/bulk_requests_provider.dart';
import '../../../bulk_requests/presentation/widgets/bulk_item_picker_sheet.dart';
import '../../../bulk_requests/presentation/widgets/bulk_widgets.dart';

enum _Step { details, items, sent }

/// Profile → Bulk order. The customer sends a request (who they are, what
/// they need and how many); the team prices it and emails a quote and
/// invoice. Payment is handled outside the app.
class BulkOrderScreen extends ConsumerStatefulWidget {
  const BulkOrderScreen({super.key});

  @override
  ConsumerState<BulkOrderScreen> createState() => _BulkOrderScreenState();
}

class _BulkOrderScreenState extends ConsumerState<BulkOrderScreen> {
  final _detailsKey = GlobalKey<FormState>();
  final _business = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();

  _Step _step = _Step.details;
  BulkLineList _lines = const BulkLineList();
  bool _busy = false;
  String? _sentNumber;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _email.text = user.email;
      final phone = user.phone ?? '';
      // Show the profile number the way a customer types it.
      _phone.text = phone.startsWith('+91') ? phone.substring(3) : phone;
    }
    for (final c in [_business, _email, _phone]) {
      c.addListener(_onDetailsChanged);
    }
  }

  void _onDetailsChanged() => setState(() {});

  @override
  void dispose() {
    for (final c in [_business, _email, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _detailsValid => BulkValidators.detailsValid(
        businessName: _business.text,
        email: _email.text,
        phone: _phone.text,
      );

  void _continue() {
    if (!(_detailsKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = _Step.items);
  }

  Future<void> _addItem() async {
    FocusScope.of(context).unfocus();
    if (_lines.isFull) {
      _snack('You can add up to ${BulkLimits.maxLines} items per request.');
      return;
    }
    final line = await showBulkItemPicker(context, current: _lines);
    if (line == null || !mounted) return;
    final existed = _lines.byKey(line.key) != null;
    setState(() => _lines = _lines.add(line));
    if (existed) _snack('${line.name} is already on the list — quantity increased.');
  }

  Future<void> _submit() async {
    if (_lines.isEmpty || _busy) return;
    final notesError = BulkValidators.notes(_notes.text);
    if (notesError != null) {
      _snack(notesError);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final draft = BulkRequestDraft.fromForm(
      businessName: _business.text,
      email: _email.text,
      phone: _phone.text,
      lines: _lines,
      notes: _notes.text,
    );
    try {
      final created =
          await ref.read(bulkRequestsProvider.notifier).submit(draft);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _sentNumber = created.requestNumber;
        _step = _Step.sent;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(e is Failure ? e.message : "Couldn't send your request. Please try again.");
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _back() {
    if (_step == _Step.items) {
      setState(() => _step = _Step.details);
      return;
    }
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (eyebrow, title, subtitle) = switch (_step) {
      _Step.details => (
          'Step 1 of 2',
          'Bulk order',
          "Tell us what you need in bulk — we'll send you a quote and invoice.",
        ),
      _Step.items => (
          'Step 2 of 2',
          'What do you need?',
          'Add products, categories or your own items, with the quantity for each.',
        ),
      _Step.sent => ('Request sent', 'Thank you', ''),
    };
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: _step != _Step.items,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == _Step.items) {
          setState(() => _step = _Step.details);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        appBar: HhAppBar(
          title: 'Bulk order',
          onBack: _step == _Step.sent ? null : _back,
          actions: [
            Semantics(
              button: true,
              label: 'My requests',
              child: HhIconButton(
                key: const Key('bulk_order_my_requests_btn'),
                icon: Icons.receipt_long_outlined,
                onTap: () => context.push(AppRoutes.bulkRequests),
              ),
            ),
          ],
        ),
        bottomNavigationBar: switch (_step) {
          _Step.details => HhStickyBar(
              child: AppButton(
                key: const Key('bulk_order_continue_btn'),
                label: 'Continue',
                trailingIcon: const Icon(Icons.arrow_forward_rounded),
                onTap: _detailsValid ? _continue : null,
              ),
            ),
          _Step.items => HhStickyBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    key: const Key('bulk_order_submit_btn'),
                    label: 'Submit request',
                    isLoading: _busy,
                    onTap: _lines.isEmpty ? null : _submit,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'No payment now — our team will email you a quote and invoice.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
          _Step.sent => null,
        },
        // A fresh scope per step, so each step's sections cascade in.
        body: RevealScope(
          key: ValueKey(_step),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              bottomPad + (_step == _Step.sent ? AppSpacing.xxl : 132),
            ),
            children: [
              if (_step != _Step.sent) ...[
                Reveal(
                  child: _Intro(
                    step: _step == _Step.details ? 1 : 2,
                    eyebrow: eyebrow,
                    title: title,
                    subtitle: subtitle,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
              switch (_step) {
                _Step.details => _buildDetails(),
                _Step.items => _buildItems(),
                _Step.sent => _buildSent(title),
              },
            ],
          ),
        ),
      ),
    );
  }

  // ── Step 1 ──
  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Form(
          key: _detailsKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Eyebrow('Your details'),
              AppTextField(
                key: const Key('bulk_order_business_field'),
                label: 'Business name',
                hint: 'Registered or trading name',
                controller: _business,
                validator: BulkValidators.businessName,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(BulkLimits.nameMax),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                key: const Key('bulk_order_email_field'),
                label: 'Email',
                hint: 'you@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: BulkValidators.email,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                key: const Key('bulk_order_phone_field'),
                label: 'Mobile number (optional)',
                hint: '10-digit mobile number',
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d+ \-]')),
                ],
                validator: BulkValidators.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),
        HhListGroup(
          header: 'Already sent one?',
          children: [
            HhListRow(
              key: const Key('bulk_order_my_requests_link'),
              icon: Icons.receipt_long_outlined,
              title: 'My bulk requests',
              subtitle: 'Status, quotes and invoices',
              onTap: () => context.push(AppRoutes.bulkRequests),
            ),
          ],
        ),
      ],
    );
  }

  // ── Step 2 ──
  Widget _buildItems() {
    final lines = _lines.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HhListGroup(
          header: 'Requesting as',
          children: [
            HhListRow(
              icon: Icons.storefront_outlined,
              title: _business.text.trim(),
              subtitle: _email.text.trim(),
              chevron: false,
              trailing: Text(
                'Edit',
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 13,
                  color: AppColors.accentDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => setState(() => _step = _Step.details),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        _Eyebrow(
          'Items',
          trailing: lines.isEmpty
              ? null
              : '${lines.length} ${lines.length == 1 ? 'item' : 'items'} · ${_lines.totalQty} units',
        ),
        HhCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 26,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'No items yet. Add a product, a category or describe an item.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, indent: AppSpacing.lg + 44 + 12),
                _LineTile(
                  key: ValueKey(lines[i].key),
                  line: lines[i],
                  index: i,
                  onQty: (q) =>
                      setState(() => _lines = _lines.setQty(lines[i].key, q)),
                  onRemove: () =>
                      setState(() => _lines = _lines.remove(lines[i].key)),
                ),
              ],
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppButton(
                  key: const Key('bulk_order_add_item_btn'),
                  label: lines.isEmpty ? 'Add item' : 'Add another item',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  leadingIcon: const Icon(Icons.add_rounded),
                  onTap: _lines.isFull ? null : _addItem,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const _Eyebrow('Anything else?'),
        AppTextField(
          key: const Key('bulk_order_notes_field'),
          label: 'Notes (optional)',
          hint: 'Delivery date, brand preferences, anything else',
          controller: _notes,
          maxLines: 3,
          textInputAction: TextInputAction.newline,
          inputFormatters: [
            LengthLimitingTextInputFormatter(BulkLimits.notesMax),
          ],
        ),
      ],
    );
  }

  // ── Done ──
  Widget _buildSent(String title) {
    final number = (_sentNumber ?? '').isEmpty ? '' : ' $_sentNumber';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.huge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            child: Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.successSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.success,
                  size: 36,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Reveal(
            index: 1,
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displayLg,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Request$number sent.',
                  key: const Key('bulk_order_sent_title'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleMd,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "We'll review it and email you a quote and invoice.",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Reveal(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  key: const Key('bulk_order_view_requests_btn'),
                  label: 'View my requests',
                  onTap: () => context.pushReplacement(AppRoutes.bulkRequests),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const Key('bulk_order_back_profile_btn'),
                  label: 'Back to profile',
                  variant: AppButtonVariant.secondary,
                  onTap: () => context.go(AppRoutes.profile),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the customer is in the form: a two-part progress rule, the step's
/// title and a line of help.
class _Intro extends StatelessWidget {
  final int step;
  final String eyebrow;
  final String title;
  final String subtitle;
  const _Intro({
    required this.step,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 1; i <= 2; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.slow,
                  curve: AppMotion.emphasized,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? AppColors.primary : AppColors.stroke,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(eyebrow.toUpperCase(), style: AppTextStyles.eyebrow),
        const SizedBox(height: 6),
        Text(title, style: AppTextStyles.displayLg),
        const SizedBox(height: 6),
        Text(subtitle, style: AppTextStyles.bodyMd),
      ],
    );
  }
}

/// Small caps label over a section, with an optional note on the right.
class _Eyebrow extends StatelessWidget {
  final String text;
  final String? trailing;
  const _Eyebrow(this.text, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(text.toUpperCase(), style: AppTextStyles.eyebrow),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  final BulkDraftLine line;
  final int index;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  const _LineTile({
    super.key,
    required this.line,
    required this.index,
    required this.onQty,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md + 2,
        AppSpacing.xs,
        AppSpacing.md + 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BulkItemIcon(
            name: line.name,
            imageUrl: line.imageUrl,
            tint: line.tint,
            isCustom: line.isCustom,
            isProduct: line.isProduct,
            index: index,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  line.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm,
                ),
                const SizedBox(height: AppSpacing.md - 2),
                BulkQtyControl(value: line.qty, onChanged: onQty),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Remove ${line.name}',
            child: HhIconButton(
              key: Key('bulk_line_remove_${line.key}'),
              icon: Icons.delete_outline_rounded,
              background: Colors.transparent,
              color: AppColors.textTertiary,
              onTap: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}
