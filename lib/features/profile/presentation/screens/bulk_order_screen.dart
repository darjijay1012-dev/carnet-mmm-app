import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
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
          'STEP 1 OF 2',
          'Bulk order',
          "Tell us what you need in bulk — we'll send you a quote and invoice.",
        ),
      _Step.items => (
          'STEP 2 OF 2',
          'What do you need?',
          'Add products, categories or your own items, with the quantity for each.',
        ),
      _Step.sent => (
          'REQUEST SENT',
          'Thank you',
          "We'll review your request and email you a quote.",
        ),
    };

    return PopScope(
      canPop: _step != _Step.items,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == _Step.items) {
          setState(() => _step = _Step.details);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(10),
            child: HhBackButton(
              circle: true,
              color: AppColors.textOnPrimary,
              background: AppColors.textOnPrimary.withOpacity(0.2),
              onPressed: _step == _Step.sent ? null : _back,
            ),
          ),
          title: Text(
            'Bulk order',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 17,
              color: AppColors.textOnPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: TextButton.icon(
                key: const Key('bulk_order_my_requests_btn'),
                onPressed: () => context.push(AppRoutes.bulkRequests),
                icon: const Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: AppColors.textOnPrimary,
                ),
                label: Text(
                  'My requests',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(eyebrow: eyebrow, title: title, subtitle: subtitle),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: switch (_step) {
                _Step.details => _buildDetails(),
                _Step.items => _buildItems(),
                _Step.sent => _buildSent(),
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 1 ──
  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HhCard(
          child: Form(
            key: _detailsKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BulkCardTitle('Your details'),
                const SizedBox(height: AppSpacing.md),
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
                const SizedBox(height: AppSpacing.md - 2),
                AppTextField(
                  key: const Key('bulk_order_email_field'),
                  label: 'Email',
                  hint: 'you@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: BulkValidators.email,
                ),
                const SizedBox(height: AppSpacing.md - 2),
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
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  key: const Key('bulk_order_continue_btn'),
                  label: 'Continue',
                  onTap: _detailsValid ? _continue : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _MyRequestsLink(onTap: () => context.push(AppRoutes.bulkRequests)),
      ],
    );
  }

  // ── Step 2 ──
  Widget _buildItems() {
    final lines = _lines.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HhCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 2,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _business.text.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _email.text.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _step = _Step.details),
                child: const Text('Edit'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        HhCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BulkCardTitle(
                'Items',
                trailing: lines.isEmpty
                    ? null
                    : Text(
                        '${lines.length} ${lines.length == 1 ? 'item' : 'items'} · ${_lines.totalQty} units',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    'No items yet. Add a product, a category or describe an item.',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                  ),
                ),
              for (var i = 0; i < lines.length; i++) ...[
                _LineTile(
                  key: ValueKey(lines[i].key),
                  line: lines[i],
                  index: i,
                  onQty: (q) =>
                      setState(() => _lines = _lines.setQty(lines[i].key, q)),
                  onRemove: () =>
                      setState(() => _lines = _lines.remove(lines[i].key)),
                ),
                const Divider(height: AppSpacing.xl),
              ],
              AppButton(
                key: const Key('bulk_order_add_item_btn'),
                label: 'Add item',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                leadingIcon: const Icon(Icons.add_rounded),
                onTap: _lines.isFull ? null : _addItem,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        HhCard(
          child: AppTextField(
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
        ),
        const SizedBox(height: AppSpacing.lg),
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
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  // ── Done ──
  Widget _buildSent() {
    final number = (_sentNumber ?? '').isEmpty ? '' : ' $_sentNumber';
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.successSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.success,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Request$number sent.',
            key: const Key('bulk_order_sent_title'),
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(height: 6),
          Text(
            "We'll email you a quote and invoice.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            key: const Key('bulk_order_view_requests_btn'),
            label: 'View my requests',
            onTap: () => context.pushReplacement(AppRoutes.bulkRequests),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            key: const Key('bulk_order_back_profile_btn'),
            label: 'Back to Profile',
            variant: AppButtonVariant.secondary,
            onTap: () => context.go(AppRoutes.profile),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  const _Header({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        MediaQuery.paddingOf(context).top + AppSpacing.huge + AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 11,
              color: AppColors.accent,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: AppTextStyles.displayLg.copyWith(
              fontSize: 22,
              color: AppColors.textOnPrimary,
              letterSpacing: -0.4,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTextStyles.bodyMd.copyWith(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textOnPrimary.withOpacity(0.75),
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
    return Row(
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
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                line.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySm.copyWith(fontSize: 11),
              ),
              const SizedBox(height: AppSpacing.sm),
              BulkQtyControl(value: line.qty, onChanged: onQty),
            ],
          ),
        ),
        HhIconButton(
          key: Key('bulk_line_remove_${line.key}'),
          icon: Icons.delete_outline_rounded,
          color: AppColors.textTertiary,
          iconSize: 20,
          onTap: onRemove,
        ),
      ],
    );
  }
}

class _MyRequestsLink extends StatelessWidget {
  final VoidCallback onTap;
  const _MyRequestsLink({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      key: const Key('bulk_order_my_requests_link'),
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 20,
            color: AppColors.accent,
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              'My bulk requests',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 14,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
