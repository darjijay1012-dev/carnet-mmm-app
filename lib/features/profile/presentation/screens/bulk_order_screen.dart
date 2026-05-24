import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/bulk_inquiry_repository.dart';

class BulkOrderScreen extends ConsumerStatefulWidget {
  const BulkOrderScreen({super.key});

  @override
  ConsumerState<BulkOrderScreen> createState() => _BulkOrderScreenState();
}

class _BulkOrderScreenState extends ConsumerState<BulkOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _institution = TextEditingController();
  final _products = TextEditingController();
  final _quantity = TextEditingController();
  final _requiredBy = TextEditingController();
  final _contact = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _requiredDate;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _name.text = user.name ?? '';
      _contact.text = user.phone;
      _email.text = user.email ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _institution,
      _products,
      _quantity,
      _requiredBy,
      _contact,
      _email,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _requiredDate = picked;
        _requiredBy.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final res = await ref.read(bulkInquiryRepositoryProvider).submit(
          BulkInquiryDraft(
            name: _name.text.trim(),
            institution: _institution.text.trim().isEmpty
                ? null
                : _institution.text.trim(),
            productsNeeded: _products.text.trim(),
            quantity:
                _quantity.text.trim().isEmpty ? null : _quantity.text.trim(),
            requiredBy: _requiredDate,
            phone: _contact.text.trim(),
            email: _email.text.trim().isEmpty ? null : _email.text.trim(),
            notes:
                _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Inquiry submitted — we'll call you within 24h.")),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          ),
        ),
        title: Text(
          'Bulk / Institutional',
          style: AppTextStyles.titleMd.copyWith(
            fontSize: 17,
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.huge,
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
                    'FOR INSTITUTIONS',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: AppColors.accent,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Special Prices for Bulk Buyers',
                    style: AppTextStyles.displayLg.copyWith(
                      fontSize: 22,
                      color: AppColors.textOnPrimary,
                      letterSpacing: -0.4,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Schools · Offices · Institutions',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: Row(
                children: const [
                  Expanded(
                      child: _MiniCard(
                          icon: Icons.phone_outlined,
                          label: 'Call back in 24h')),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                      child: _MiniCard(
                          icon: Icons.local_shipping_outlined,
                          label: 'Free delivery')),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                      child: _MiniCard(
                          icon: Icons.local_offer_outlined,
                          label: 'Best price')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: HhCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your Inquiry',
                        style: AppTextStyles.titleMd.copyWith(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      key: const Key('bulk_order_name_field'),
                      label: 'Your Name',
                      hint: 'Full name',
                      controller: _name,
                      validator: (v) => (v ?? '').trim().length < 2
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    AppTextField(
                      key: const Key('bulk_order_company_field'),
                      label: 'School / Company Name (optional)',
                      hint: 'Institution name',
                      controller: _institution,
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    AppTextField(
                      key: const Key('bulk_order_products_field'),
                      label: 'Products Needed',
                      hint:
                          'e.g., 200 notebooks, 50 geometry boxes, 100 ballpoint pens…',
                      maxLines: 4,
                      controller: _products,
                      validator: (v) => (v ?? '').trim().length < 3
                          ? 'Describe what you need'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            key: const Key('bulk_order_quantity_field'),
                            label: 'Quantity (optional)',
                            hint: '500+',
                            controller: _quantity,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Expanded(
                          child: AppTextField(
                            key: const Key('bulk_order_required_by_field'),
                            label: 'Required By (optional)',
                            hint: 'DD/MM/YYYY',
                            controller: _requiredBy,
                            readOnly: true,
                            onTap: _pickDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    AppTextField(
                      key: const Key('bulk_order_contact_field'),
                      label: 'Contact Number',
                      controller: _contact,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d+]')),
                      ],
                      validator: (v) {
                        final t = (v ?? '').trim().replaceAll(' ', '');
                        if (!RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(t)) {
                          return 'Enter E.164 phone (e.g. +919876543210)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    AppTextField(
                      key: const Key('bulk_order_email_field'),
                      label: 'Email (optional)',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AppSpacing.md - 2),
                    AppTextField(
                      key: const Key('bulk_order_notes_field'),
                      label: 'Additional Notes (optional)',
                      maxLines: 3,
                      controller: _notes,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      key: const Key('bulk_order_submit_btn'),
                      label: _busy ? 'Submitting…' : 'Submit Inquiry',
                      onTap: _busy ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
