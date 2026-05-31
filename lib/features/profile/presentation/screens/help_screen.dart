import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class _Faq {
  final String q;
  final String? a;
  final bool open;
  const _Faq(this.q, {this.a, this.open = false});
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    _Faq('How can I track my order?',
        a:
            "Go to My Orders, tap the order, and tap \"Track Live\" to see real-time delivery status with your delivery agent's location.",
        open: true),
    _Faq('What is your return policy?'),
    _Faq('How long does delivery take?'),
    _Faq('Can I cancel an order after placing it?'),
    _Faq('Do you offer bulk discounts?'),
    _Faq('Which payment methods do you accept?'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Help & Support', style: AppTextStyles.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Get in touch with our customer support team',
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _ContactCard(
                  key: const Key('help_contact_whatsapp_card'),
                  icon: Icons.chat_outlined,
                  label: 'WhatsApp',
                  sub: 'Chat with us',
                  tint: AppColors.tintMint,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: _ContactCard(
                  key: const Key('help_contact_call_card'),
                  icon: Icons.phone_outlined,
                  label: 'Call',
                  sub: '10am – 9pm',
                  tint: AppColors.accentSurface,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: _ContactCard(
                  key: const Key('help_contact_email_card'),
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  sub: 'Within 24h',
                  tint: AppColors.primarySurface,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Frequently Asked Questions',
              style: AppTextStyles.titleMd
                  .copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm + 2),
          HhCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < _faqs.length; i++) ...[
                  Padding(
                    key: Key('help_faq_${i}_row'),
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _faqs[i].q,
                                style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: _faqs[i].open
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              _faqs[i].open
                                  ? Icons.expand_more_rounded
                                  : Icons.chevron_right_rounded,
                              size: 16,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                        if (_faqs[i].open && _faqs[i].a != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(_faqs[i].a!,
                              style: AppTextStyles.bodyMd.copyWith(
                                  fontSize: 12.5, height: 1.55)),
                        ],
                      ],
                    ),
                  ),
                  if (i < _faqs.length - 1)
                    const Divider(
                        color: Color(0xFFEFEEEA), height: 1, indent: 14, endIndent: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Still need help?',
              style: AppTextStyles.titleMd
                  .copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm + 2),
          HhCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(key: const Key('help_subject_field'), label: 'Subject', hint: "What's your concern?"),
                const SizedBox(height: AppSpacing.md),
                AppTextField(key: const Key('help_order_id_field'), label: 'Order ID (Optional)', hint: 'CN-XXXXXX'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  key: const Key('help_description_field'),
                  label: 'Describe Your Issue',
                  hint: 'Tell us more...',
                  maxLines: 4,
                ),
                const SizedBox(height: AppSpacing.md + 2),
                AppButton(key: const Key('help_raise_ticket_btn'), label: 'Raise a Ticket', onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color tint;
  final Color color;
  const _ContactCard({
    super.key,
    required this.icon,
    required this.label,
    required this.sub,
    required this.tint,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: AppTextStyles.labelMd
                  .copyWith(fontSize: 12.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(sub,
              style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
