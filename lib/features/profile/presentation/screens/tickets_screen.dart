import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_connection_state.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/hh_status_badge.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/support_repository.dart';
import '../providers/support_provider.dart';

/// The customer's support tickets.
///
/// This screen is the other half of Help & Support: raising a ticket used to
/// be a one-way action, with the reply arriving only by email and push and
/// nowhere to read it in the app.
class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(supportTicketsProvider);
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final padding = EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.md,
      AppSpacing.gutter,
      bottomPad + AppSpacing.xxl,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(title: 'My tickets'),
      body: HhNetworkAware(
        child: tickets.when(
          loading: () => ListView.separated(
            padding: padding,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, _) => HhShimmerBox(
              height: 84,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
          ),
          error: (err, _) => HhConnectionState(
            issue: err is Failure && isConnectivityFailure(err)
                ? ConnectionIssue.offline
                : ConnectionIssue.serverDown,
            detail: 'We couldn\'t load your tickets.',
            onRetry: () => ref.read(supportTicketsProvider.notifier).refresh(),
          ),
          data: (rows) {
            if (rows.isEmpty) {
              return HhEmptyView(
                icon: Icons.support_agent_rounded,
                title: 'No tickets yet',
                message: 'When you raise something with us from Help & '
                    'Support, the conversation lives here.',
                action: AppButton(
                  label: 'Get help',
                  fullWidth: false,
                  size: AppButtonSize.medium,
                  onTap: () => context.push(AppRoutes.help),
                ),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () =>
                  ref.read(supportTicketsProvider.notifier).refresh(),
              child: RevealScope(
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: padding,
                  itemCount: rows.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => Reveal(
                    index: math.min(i, 8),
                    child: _TicketCard(ticket: rows[i]),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final SupportTicketSummary ticket;
  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      onTap: () => context.push('/support/tickets/${ticket.id}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The dot is resolved per card rather than up front: it reads from
          // local storage, and a list of tickets should not wait on it.
          FutureBuilder<bool>(
            future: SupportReadMarks.hasUnread(ticket),
            builder: (context, snap) => _TicketGlyph(unread: snap.data == true),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.subject,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLg.copyWith(fontSize: 14.5),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    TicketStatusBadge(status: ticket.status),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _when(ticket.lastMessageAt ?? ticket.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The ticket glyph, with a gold dot when support has replied since the
/// customer last opened the thread.
class _TicketGlyph extends StatelessWidget {
  final bool unread;
  const _TicketGlyph({required this.unread});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: unread ? AppColors.accentSurface : AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            ),
            child: Icon(
              Icons.confirmation_number_outlined,
              size: 19,
              color: unread ? AppColors.accentDark : AppColors.primary,
            ),
          ),
          Positioned(
            top: -2,
            right: -2,
            child: AnimatedScale(
              scale: unread ? 1 : 0,
              duration: AppMotion.base,
              curve: AppMotion.spring,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _when(DateTime? at) {
  if (at == null) return '';
  final local = at.toLocal();
  final diff = DateTime.now().difference(local);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('d MMM').format(local);
}

/// A ticket's status as a pill, shared by the list and the thread.
class TicketStatusBadge extends StatelessWidget {
  final TicketStatus status;
  const TicketStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      TicketStatus.open => (AppColors.accentDark, AppColors.accentSurface),
      TicketStatus.inProgress => (AppColors.primary, AppColors.primarySurface),
      TicketStatus.resolved => (AppColors.success, AppColors.successSurface),
      TicketStatus.closed => (AppColors.textSecondary, AppColors.surfaceVariant),
    };
    return HhStatusBadge(label: status.label, background: bg, foreground: fg);
  }
}
