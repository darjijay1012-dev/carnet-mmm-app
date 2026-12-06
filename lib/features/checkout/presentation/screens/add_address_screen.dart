import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../app_config/data/app_config_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/domain/address_models.dart';
import '../../../profile/presentation/providers/address_provider.dart';

class AddAddressScreen extends ConsumerStatefulWidget {
  const AddAddressScreen({super.key});

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pincode = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _landmark = TextEditingController();

  String _type = 'Home';
  bool _default = true;
  bool _saving = false;
  bool _pincodeLookupBusy = false;
  String? _pincodeError;

  Timer? _pincodeDebounce;

  @override
  void initState() {
    super.initState();
    _pincode.addListener(_onPincodeChanged);
    final userPhone = ref.read(authProvider).user?.phone;
    if (userPhone != null && userPhone.isNotEmpty) {
      _phone.text = userPhone;
    }
  }

  @override
  void dispose() {
    _pincodeDebounce?.cancel();
    _pincode.removeListener(_onPincodeChanged);
    for (final c in [
      _name,
      _phone,
      _pincode,
      _city,
      _state,
      _line1,
      _line2,
      _landmark,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onPincodeChanged() {
    final pc = _pincode.text.trim();
    _pincodeDebounce?.cancel();
    if (pc.length != 6 || !RegExp(r'^\d{6}$').hasMatch(pc)) {
      setState(() => _pincodeError = null);
      return;
    }
    _pincodeDebounce = Timer(const Duration(milliseconds: 350), () {
      _lookupPincode(pc);
    });
  }

  Future<void> _lookupPincode(String pincode) async {
    setState(() {
      _pincodeLookupBusy = true;
      _pincodeError = null;
    });
    final res =
        await ref.read(appConfigRepositoryProvider).lookupPincode(pincode);
    if (!mounted) return;
    // The customer changed the pincode while this was in flight: a late
    // answer for the old one must not overwrite the newer lookup.
    if (_pincode.text.trim() != pincode) return;
    res.fold(
      (f) => setState(() {
        _pincodeLookupBusy = false;
        _pincodeError = f.message;
      }),
      (lookup) => setState(() {
        _pincodeLookupBusy = false;
        if (!lookup.serviceable) {
          _pincodeError = 'Not serviceable in this pincode';
        } else {
          if (lookup.city != null) _city.text = lookup.city!;
          if (lookup.state != null) _state.text = lookup.state!;
        }
      }),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final draft = AddressDraft(
      name: _name.text.trim(),
      // The API stores E.164 (+91XXXXXXXXXX). A plain 10-digit mobile used to
      // be sent as typed and was rejected with a bare "Invalid".
      phone: toE164India(_phone.text) ?? _phone.text.trim(),
      line1: _line1.text.trim(),
      line2: _line2.text.trim().isEmpty ? null : _line2.text.trim(),
      landmark: _landmark.text.trim().isEmpty ? null : _landmark.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      pincode: _pincode.text.trim(),
      type: _type,
      isDefault: _default,
    );
    final res = await ref.read(addressesProvider.notifier).add(draft);
    if (!mounted) return;
    setState(() => _saving = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message)),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Address saved')),
        );
        context.pop();
      },
    );
  }

  String? _required(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _phoneValidator(String? v) {
    // Same rule as what is sent: a 10-digit Indian mobile (with or without
    // +91 / a leading 0) or a full international number.
    if (toE164India(v) == null) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  String? _pincodeValidator(String? v) {
    if (!RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())) {
      return '6-digit pincode required';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Add New Address', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            key: const Key('add_address_save_btn'),
            label: _saving ? 'Saving…' : 'Save Address',
            onTap: _saving ? null : _save,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AppTextField(
              key: const Key('add_address_name_field'),
              label: 'Full Name',
              controller: _name,
              validator: Validators.name,
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('add_address_phone_field'),
              label: 'Mobile Number',
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: _phoneValidator,
            ),
            const SizedBox(height: AppSpacing.md + 2),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        key: const Key('add_address_pincode_field'),
                        label: 'Pincode',
                        controller: _pincode,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        suffix: _pincodeLookupBusy
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              )
                            : null,
                        validator: _pincodeValidator,
                      ),
                      if (_pincodeError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, left: 6),
                          child: Text(
                            _pincodeError!,
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.error, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    key: const Key('add_address_city_field'),
                    label: 'City',
                    controller: _city,
                    validator: (v) => _required(v, 'City'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('add_address_state_field'),
              label: 'State',
              controller: _state,
              validator: (v) => _required(v, 'State'),
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('add_address_line1_field'),
              label: 'Address Line 1',
              controller: _line1,
              validator: (v) => _required(v, 'Address line 1'),
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('add_address_line2_field'),
              label: 'Address Line 2 (Optional)',
              hint: 'Apartment, suite, etc.',
              controller: _line2,
            ),
            const SizedBox(height: AppSpacing.md + 2),
            AppTextField(
              key: const Key('add_address_landmark_field'),
              label: 'Landmark (Optional)',
              controller: _landmark,
            ),
            const SizedBox(height: AppSpacing.md + 2),
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 2),
              child: Text(
                'Address Type',
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Row(
              children: [
                for (final t in ['Home', 'Office', 'Other'])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: HhChip(
                      key: Key('add_address_type_${t.toLowerCase()}_chip'),
                      label: t,
                      variant: _type == t
                          ? HhChipVariant.active
                          : HhChipVariant.outline,
                      onTap: () => setState(() => _type = t),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    key: const Key('add_address_default_checkbox'),
                    onTap: () => setState(() => _default = !_default),
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color:
                            _default ? AppColors.accent : AppColors.surface,
                        border: Border.all(
                          color:
                              _default ? AppColors.accent : AppColors.stroke,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: _default
                          ? const Icon(Icons.check_rounded,
                              size: 12, color: AppColors.textPrimary)
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Text(
                    'Make this my default address',
                    style: AppTextStyles.labelMd.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
