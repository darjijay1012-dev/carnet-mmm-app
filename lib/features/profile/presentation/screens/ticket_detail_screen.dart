import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../data/support_repository.dart';
import '../providers/support_provider.dart';
import 'tickets_screen.dart' show TicketStatusBadge;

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

  /// Height of the reply bar floating over the thread, measured after layout.
  double _composerHeight = 72;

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
    final loaded = ticket.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: loaded?.subject ?? 'Ticket',
        subtitle: loaded == null
            ? null
            : loaded.orderId != null
                ? 'About order ${loaded.orderId}'
                : 'Reference ${loaded.id}',
        actions: [
          if (loaded != null) TicketStatusBadge(status: loaded.status),
        ],
      ),
      body: ticket.when(
        loading: () => const _ThreadSkeleton(),
        error: (err, _) => HhConnectionState(
          issue: err is Failure && isConnectivityFailure(err)
              ? ConnectionIssue.offline
              : ConnectionIssue.serverDown,
          detail: "We couldn't open this conversation.",
          onRetry: () =>
              ref.read(supportTicketProvider(widget.ticketId).notifier).refresh(),
        ),
        data: (t) => Stack(
          children: [
            Positioned.fill(
              child: ListView.separated(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  _composerHeight + AppSpacing.lg,
                ),
                itemCount: t.thread.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.lg),
                itemBuilder: (context, i) => _Bubble(message: t.thread[i]),
              ),
            ),
            // The reply box floats over the end of the thread; messages blur
            // beneath it as they scroll.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _SizeReporter(
                onHeight: (h) {
                  if (mounted && (h - _composerHeight).abs() > 0.5) {
                    setState(() => _composerHeight = h);
                  }
                },
                child: t.status.isLive
                    ? _ReplyBar(
                        controller: _reply,
                        sending: _sending,
                        onSend: _send,
                      )
                    : const _ClosedNotice(),
              ),
            ),
          ],
        ),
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
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            message.message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    final fromSupport = message.isFromSupport;
    const tail = Radius.circular(6);
    const round = Radius.circular(AppRadius.xl - 2);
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
                horizontal: AppSpacing.lg - 2,
                vertical: AppSpacing.md - 1,
              ),
              decoration: BoxDecoration(
                color: fromSupport ? AppColors.surface : AppColors.primary,
                border: fromSupport
                    ? Border.all(color: AppColors.divider)
                    : null,
                borderRadius: BorderRadius.only(
                  topLeft: round,
                  topRight: round,
                  bottomLeft: fromSupport ? tail : round,
                  bottomRight: fromSupport ? round : tail,
                ),
                boxShadow: fromSupport ? null : AppShadows.soft,
              ),
              child: Text(
                message.message,
                style: AppTextStyles.bodyMd.copyWith(
                  fontSize: 14,
                  color: fromSupport
                      ? AppColors.textPrimary
                      : AppColors.textOnPrimary,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '${fromSupport ? 'Support' : 'You'}${message.createdAt == null ? '' : ' · ${DateFormat('d MMM, h:mm a').format(message.createdAt!.toLocal())}'}',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11),
              ),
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
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      borderSide: const BorderSide(color: AppColors.divider),
    );
    return HhStickyBar(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm + 2,
        AppSpacing.md,
        AppSpacing.sm + 2,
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
              style: AppTextStyles.bodyLg.copyWith(
                fontSize: 14.5,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Write a reply…',
                counterText: '',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 13,
                ),
                border: pill,
                enabledBorder: pill,
                focusedBorder: pill.copyWith(
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          IconButton(
            key: const Key('ticket_reply_send_btn'),
            tooltip: 'Send',
            onPressed: sending ? null : onSend,
            style: IconButton.styleFrom(
              fixedSize: const Size(46, 46),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              disabledBackgroundColor: AppColors.primary,
              disabledForegroundColor: AppColors.textOnPrimary,
              shape: const CircleBorder(),
            ),
            icon: AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.emphasized,
              child: sending
                  ? const SizedBox(
                      key: ValueKey('sending'),
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        strokeCap: StrokeCap.round,
                        color: AppColors.textOnPrimary,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_upward_rounded,
                      key: ValueKey('send'),
                      size: 21,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosedNotice extends StatelessWidget {
  const _ClosedNotice();

  @override
  Widget build(BuildContext context) {
    return HhStickyBar(
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'This ticket is closed. Raise a new one from Help & Support if '
              'you still need a hand.',
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder bubbles while the thread loads.
class _ThreadSkeleton extends StatelessWidget {
  const _ThreadSkeleton();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    Widget bubble(double width, double height, {required bool right}) => Align(
          alignment: right ? Alignment.centerRight : Alignment.centerLeft,
          child: HhShimmerBox(
            width: width,
            height: height,
            borderRadius: BorderRadius.circular(AppRadius.xl - 2),
          ),
        );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.gutter,
      ),
      children: [
        bubble(w * 0.62, 64, right: true),
        const SizedBox(height: AppSpacing.xl),
        bubble(w * 0.7, 84, right: false),
        const SizedBox(height: AppSpacing.xl),
        bubble(w * 0.45, 44, right: true),
      ],
    );
  }
}

/// Reports its child's height after each layout, so the thread can leave
/// room for the reply bar as it grows to several lines.
class _SizeReporter extends SingleChildRenderObjectWidget {
  final ValueChanged<double> onHeight;
  const _SizeReporter({required this.onHeight, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h == _last) return;
    _last = h;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(h));
  }
}
