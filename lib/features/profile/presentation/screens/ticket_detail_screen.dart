import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../data/support_repository.dart';
import '../providers/support_provider.dart';

/// One support thread, with the reply box.
///
/// Reached from My Tickets and from the `support_reply` push, whose deep link
/// is `/support/tickets/:id` — tapping the notification opens this screen on
/// the conversation it is about.
class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _reply = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Opening the thread is reading it, so the dot clears even if the customer
    // never replies.
    SupportReadMarks.markSeen(widget.ticketId).then((_) {
      if (mounted) ref.invalidate(supportUnreadCountProvider);
    });
  }

  @override
  void dispose() {
    _reply.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);

    final error = await ref
        .read(supportTicketProvider(widget.ticketId).notifier)
        .send(text);

    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _reply.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = ref.watch(supportTicketProvider(widget.ticketId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text(
          ticket.valueOrNull?.subject ?? 'Ticket',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleLg,
        ),
      ),
      body: ticket.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => HhConnectionState(
          issue: err is Failure && isConnectivityFailure(err)
              ? ConnectionIssue.offline
              : ConnectionIssue.serverDown,
          detail: "We couldn't open this conversation.",
          onRetry: () =>
              ref.read(supportTicketProvider(widget.ticketId).notifier).refresh(),
        ),
        data: (t) => Column(
          children: [
            _Header(ticket: t),
            Expanded(
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: t.thread.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) => _Bubble(message: t.thread[i]),
              ),
            ),
            if (t.status.isLive)
              _ReplyBar(
                controller: _reply,
                sending: _sending,
                onSend: _send,
              )
            else
              const _ClosedNotice(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final SupportTicketDetail ticket;
  const _Header({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      color: AppColors.surface,
      child: Row(
        children: [
          Expanded(
            child: Text(
              ticket.orderId != null
                  ? 'About order ${ticket.orderId}'
                  : 'Reference ${ticket.id}',
              style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            ticket.status.label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: ticket.status.isLive
                  ? AppColors.accent
                  : AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final SupportTicketMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return Center(
        child: Text(
          message.message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
        ),
      );
    }

    final fromSupport = message.isFromSupport;
    return Align(
      alignment: fromSupport ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Column(
          crossAxisAlignment:
              fromSupport ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: fromSupport ? AppColors.surface : AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppRadius.lg),
                  topRight: const Radius.circular(AppRadius.lg),
                  bottomLeft: Radius.circular(fromSupport ? 4 : AppRadius.lg),
                  bottomRight: Radius.circular(fromSupport ? AppRadius.lg : 4),
                ),
              ),
              child: Text(
                message.message,
                style: AppTextStyles.bodyMd.copyWith(
                  fontSize: 13.5,
                  height: 1.5,
                  color: fromSupport
                      ? AppColors.textPrimary
                      : AppColors.textOnPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${fromSupport ? 'Support' : 'You'}${message.createdAt == null ? '' : ' · ${DateFormat('d MMM, h:mm a').format(message.createdAt!.toLocal())}'}',
              style: AppTextStyles.bodySm.copyWith(fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyBar extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _ReplyBar({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const Key('ticket_reply_field'),
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 4000,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Write a reply…',
                  counterText: '',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('ticket_reply_send_btn'),
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              color: AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClosedNotice extends StatelessWidget {
  const _ClosedNotice();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        color: AppColors.surfaceVariant,
        child: Text(
          'This ticket is closed. Raise a new one from Help & Support if you '
          'still need a hand.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
        ),
      ),
    );
  }
}
