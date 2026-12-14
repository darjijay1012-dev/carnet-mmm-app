import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/reveal.dart';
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
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(title: 'Help & support'),
      body: HhNetworkAware(
        child: RevealScope(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              bottomPad + AppSpacing.xxl,
            ),
            children: [
              Reveal(
                child: HhListGroup(
                  header: 'Contact us',
                  children: [
                    HhListRow(
                      key: const Key('help_contact_call_card'),
                      icon: Icons.phone_outlined,
                      iconColor: AppColors.accentDark,
                      iconTint: AppColors.accentSurface,
                      title: 'Call us',
                      subtitle: SupportContact.hours,
                      onTap: () => _openUrl(
                        SupportContact.telUrl,
                        'No dialler on this device.',
                      ),
                    ),
                    HhListRow(
                      key: const Key('help_contact_whatsapp_card'),
                      icon: Icons.chat_outlined,
                      iconColor: AppColors.success,
                      iconTint: AppColors.successSurface,
                      title: 'WhatsApp',
                      subtitle: 'Chat with us',
                      onTap: () => _openUrl(
                        SupportContact.whatsAppUrl,
                        'WhatsApp is not installed on this device.',
                      ),
                    ),
                    HhListRow(
                      key: const Key('help_contact_email_card'),
                      icon: Icons.mail_outline_rounded,
                      iconTint: AppColors.primarySurface,
                      title: 'Email',
                      subtitle: 'We reply within 24 hours',
                      onTap: () => _openUrl(
                        SupportContact.mailtoUrl(subject: 'Carnet app support'),
                        'No mail app set up on this device.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl - 4),
              Reveal(
                index: 1,
                child: HhListGroup(
                  header: 'Frequently asked questions',
                  children: [
                    for (var i = 0; i < _faqs.length; i++)
                      _FaqTile(
                        key: Key('help_faq_${i}_row'),
                        faq: _faqs[i],
                        open: _openFaqs.contains(i),
                        onTap: () => setState(() => _openFaqs.contains(i)
                            ? _openFaqs.remove(i)
                            : _openFaqs.add(i)),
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
                    Text('Still need help?', style: AppTextStyles.titleLg),
                    const SizedBox(height: 2),
                    Text(
                      'Raise a ticket and our team will get back to you.',
                      style: AppTextStyles.bodySm,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    HhCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Form(
                        key: _formKey,
                        // Without this, an error stays red after the user has
                        // fixed the field — it would only clear on the next
                        // submit.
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
                                // Matches the backend's createTicketSchema
                                // (3–160).
                                if (s.length < 3) return 'Give it a short title.';
                                if (s.length > 160) return 'Max 160 characters.';
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              key: const Key('help_order_id_field'),
                              label: 'Order ID (optional)',
                              hint: 'CN-XXXXXX',
                              controller: _orderId,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              key: const Key('help_description_field'),
                              label: 'Describe your issue',
                              hint: 'Tell us more…',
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
                            const SizedBox(height: AppSpacing.xl),
                            AppButton(
                              key: const Key('help_raise_ticket_btn'),
                              label: 'Raise a ticket',
                              isLoading: _busy,
                              onTap: _busy ? null : _raiseTicket,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One question in the FAQ group. The answer unfolds beneath it and the
/// chevron turns to point at it.
class _FaqTile extends StatelessWidget {
  final _Faq faq;
  final bool open;
  final VoidCallback onTap;

  const _FaqTile({
    super.key,
    required this.faq,
    required this.open,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final answer = faq.a;
    return Semantics(
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md + 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.base,
                      curve: AppMotion.emphasized,
                      style: AppTextStyles.labelLg.copyWith(
                        fontSize: 14,
                        fontWeight: open ? FontWeight.w700 : FontWeight.w600,
                      ),
                      child: Text(faq.q),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppMotion.base,
                    curve: AppMotion.emphasized,
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: open ? AppColors.primary : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: AppMotion.base,
                curve: AppMotion.emphasized,
                alignment: Alignment.topCenter,
                child: open && answer != null
                    ? Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.sm,
                          right: AppSpacing.xxl,
                        ),
                        child: Text(
                          answer,
                          style: AppTextStyles.bodyMd.copyWith(
                            fontSize: 13.5,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
