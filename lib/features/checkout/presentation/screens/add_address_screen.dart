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
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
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
    const gap = SizedBox(height: AppSpacing.lg);
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: const HhAppBar(title: 'New address'),
      bottomNavigationBar: HhStickyBar(
        child: AppButton(
          key: const Key('add_address_save_btn'),
          label: 'Save address',
          isLoading: _saving,
          onTap: _saving ? null : _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: Builder(
          // Inside the Scaffold body the bottom padding includes the bar.
          builder: (context) => ListView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.xs,
              AppSpacing.gutter,
              MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
            ),
            children: [
              const _SectionTitle('Contact', first: true),
              AppTextField(
                key: const Key('add_address_name_field'),
                label: 'Full name',
                controller: _name,
                validator: Validators.name,
              ),
              gap,
              AppTextField(
                key: const Key('add_address_phone_field'),
                label: 'Mobile number',
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: _phoneValidator,
              ),
              const _SectionTitle('Address'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                                  padding: EdgeInsets.all(14),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      strokeCap: StrokeCap.round,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                )
                              : null,
                          validator: _pincodeValidator,
                        ),
                        if (_pincodeError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.error_outline_rounded,
                                    size: 13,
                                    color: AppColors.error,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _pincodeError!,
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.error,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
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
              gap,
              AppTextField(
                key: const Key('add_address_state_field'),
                label: 'State',
                controller: _state,
                validator: (v) => _required(v, 'State'),
              ),
              gap,
              AppTextField(
                key: const Key('add_address_line1_field'),
                label: 'Address line 1',
                hint: 'House no., building, street',
                controller: _line1,
                validator: (v) => _required(v, 'Address line 1'),
              ),
              gap,
              AppTextField(
                key: const Key('add_address_line2_field'),
                label: 'Address line 2 (optional)',
                hint: 'Apartment, suite, etc.',
                controller: _line2,
              ),
              gap,
              AppTextField(
                key: const Key('add_address_landmark_field'),
                label: 'Landmark (optional)',
                controller: _landmark,
                textInputAction: TextInputAction.done,
              ),
              const _SectionTitle('Save as'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final t in ['Home', 'Office', 'Other'])
                    Semantics(
                      selected: _type == t,
                      button: true,
                      child: HhChip(
                        key: Key('add_address_type_${t.toLowerCase()}_chip'),
                        label: t,
                        leadingIcon: switch (t) {
                          'Office' => Icons.work_outline_rounded,
                          'Other' => Icons.place_outlined,
                          _ => Icons.home_outlined,
                        },
                        height: 40,
                        variant: _type == t
                            ? HhChipVariant.active
                            : HhChipVariant.outline,
                        onTap: () => setState(() => _type = t),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () => setState(() => _default = !_default),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Make this my default address',
                                  style: AppTextStyles.labelLg,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Picked first at checkout',
                                  style: AppTextStyles.bodySm,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Switch(
                            key: const Key('add_address_default_checkbox'),
                            value: _default,
                            onChanged: (_) =>
                                setState(() => _default = !_default),
                          ),
                        ],
                      ),
                    ),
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

/// Heading for a group of fields.
class _SectionTitle extends StatelessWidget {
  final String text;
  final bool first;
  const _SectionTitle(this.text, {this.first = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        4,
        first ? AppSpacing.md : AppSpacing.xxxl - 4,
        0,
        AppSpacing.md + 2,
      ),
      child: Text(text, style: AppTextStyles.titleLg.copyWith(fontSize: 17)),
    );
  }
}
