import 'package:flutter/material.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../data/support_repository.dart';
import '../providers/support_provider.dart';

class _Faq {
  final String q;
  final String? a;
  final bool open;
  const _Faq(this.q, {this.a, this.open = false});
}

class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  // Five of these used to be questions with no answer that could not be
  // opened, and the first promised a live agent location the app does not
  // have. Answers describe what the app and store actually do.
  static const _faqs = [
    _Faq(
      'How can I track my order?',
      a: 'Open My Orders and tap the order to see its status. Once it ships, '
          'the courier and tracking (AWB) number appear there — tap Track Live '
          "to open the courier's tracking page.",
      open: true,
    ),
    _Faq(
      'What is your return policy?',
      a: 'Most products can be returned within 7 days of delivery if unused '
          'and in their original packaging. Open the order in My Orders and '
          'tap Return Items. Approved refunds go back to your original '
          'payment method.',
    ),
    _Faq(
      'How long does delivery take?',
      a: 'It depends on your location and the items. Once we confirm your '
          'order, its expected delivery date is shown on the order in My '
          'Orders, along with the courier and tracking number after it ships.',
    ),
    _Faq(
      'Can I cancel an order after placing it?',
      a: 'Yes, until it is dispatched. Open the order in My Orders and tap '
          'Cancel Order. Online payments are refunded to your original '
          'payment method.',
    ),
    _Faq(
      'Do you offer bulk discounts?',
      a: 'Yes. Send a request from Profile → Bulk order with the items and '
          'quantities you need, and we will email you a quote and invoice.',
    ),
    _Faq(
      'Which payment methods do you accept?',
      a: 'UPI, credit and debit cards, net banking and wallets through '
          'Razorpay, and Cash on Delivery on eligible orders.',
    ),
  ];

  /// Which FAQ rows are expanded; starts from each row's [_Faq.open].
  late final Set<int> _openFaqs = {
    for (var i = 0; i < _faqs.length; i++)
      if (_faqs[i].open) i,
  };

  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _orderId = TextEditingController();
  final _description = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _subject.dispose();
    _orderId.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Hands [url] to WhatsApp / the dialler / the mail app, and says so plainly
  /// when nothing on the device can take it.
  Future<void> _openUrl(String url, String failureMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  /// `POST /support/tickets` needs a signed-in user, so a guest is offered the
  /// sign-in sheet first rather than being handed a 401.
  Future<void> _raiseTicket() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!ref.read(authProvider).isAuthenticated) {
      final signedIn = await AuthInterceptSheet.show(
        context,
        heading: 'Sign in to raise a ticket',
      );
      if (!signedIn || !mounted) return;
    }

    setState(() => _busy = true);
    // Goes through the notifier rather than the repository directly so the
    // ticket list is reloaded; otherwise My Tickets keeps showing the list it
    // cached before this ticket existed.
    final failure = await ref
        .read(supportTicketsProvider.notifier)
        .create(
          SupportTicketDraft(
            subject: _subject.text.trim(),
            message: _description.text.trim(),
            orderId: _orderId.text.trim().isEmpty ? null : _orderId.text.trim(),
          ),
        );
    if (!mounted) return;
    setState(() => _busy = false);

    if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure)));
      return;
    }
    // Clear first, then reset: clearing a controller counts as an edit, and
    // with onUserInteraction validation the emptied fields would light up red.
    // reset() afterwards forgets that interaction and drops the errors.
    _subject.clear();
    _orderId.clear();
    _description.clear();
    _formKey.currentState?.reset();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ticket raised — we'll reply within 24 hours."),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Help & Support', style: AppTextStyles.titleLg),
      ),
      body: HhNetworkAware(child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Get in touch with our customer support team',
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
          ),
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
                  onTap: () => _openUrl(
                    SupportContact.whatsAppUrl,
                    'WhatsApp is not installed on this device.',
                  ),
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
                  onTap: () => _openUrl(
                    SupportContact.telUrl,
                    'No dialler on this device.',
                  ),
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
                  onTap: () => _openUrl(
                    SupportContact.mailtoUrl(subject: 'Carnet app support'),
                    'No mail app set up on this device.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Frequently Asked Questions',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          HhCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < _faqs.length; i++) ...[
                  InkWell(
                    onTap: () => setState(() => _openFaqs.contains(i)
                        ? _openFaqs.remove(i)
                        : _openFaqs.add(i)),
                    child: Padding(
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
                                  fontWeight: _openFaqs.contains(i)
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              _openFaqs.contains(i)
                                  ? Icons.expand_more_rounded
                                  : Icons.chevron_right_rounded,
                              size: 16,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                        if (_openFaqs.contains(i) && _faqs[i].a != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _faqs[i].a!,
                            style: AppTextStyles.bodyMd.copyWith(
                              fontSize: 12.5,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ),
                  if (i < _faqs.length - 1)
                    const Divider(
                      color: Color(0xFFEFEEEA),
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Still need help?',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          HhCard(
            child: Form(
              key: _formKey,
              // Without this, an error stays red after the user has fixed the
              // field — it would only clear on the next submit.
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    key: const Key('help_subject_field'),
                    label: 'Subject',
                    hint: "What's your concern?",
                    controller: _subject,
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      // Matches the backend's createTicketSchema (3–160).
                      if (s.length < 3) return 'Give it a short title.';
                      if (s.length > 160) return 'Max 160 characters.';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    key: const Key('help_order_id_field'),
                    label: 'Order ID (Optional)',
                    hint: 'CN-XXXXXX',
                    controller: _orderId,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    key: const Key('help_description_field'),
                    label: 'Describe Your Issue',
                    hint: 'Tell us more...',
                    maxLines: 4,
                    controller: _description,
                    textInputAction: TextInputAction.newline,
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.length < 2) return 'Tell us what went wrong.';
                      if (s.length > 4000) return 'Max 4000 characters.';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md + 2),
                  AppButton(
                    key: const Key('help_raise_ticket_btn'),
                    label: 'Raise a Ticket',
                    isLoading: _busy,
                    onTap: _busy ? null : _raiseTicket,
                  ),
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color tint;
  final Color color;
  final VoidCallback? onTap;
  const _ContactCard({
    super.key,
    required this.icon,
    required this.label,
    required this.sub,
    required this.tint,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      onTap: onTap,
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
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(sub, style: AppTextStyles.bodySm.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
