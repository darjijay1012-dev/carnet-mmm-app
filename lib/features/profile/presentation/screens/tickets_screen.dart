import 'package:flutter/material.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_connection_state.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('My Tickets', style: AppTextStyles.titleLg),
      ),
      body: HhNetworkAware(child: tickets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => HhConnectionState(
          issue: err is Failure && isConnectivityFailure(err)
              ? ConnectionIssue.offline
              : ConnectionIssue.serverDown,
          detail: 'We couldn\'t load your tickets.',
          onRetry: () => ref.read(supportTicketsProvider.notifier).refresh(),
        ),
        data: (rows) {
          if (rows.isEmpty) return const _NoTickets();
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(supportTicketsProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
              itemBuilder: (context, i) => _TicketCard(ticket: rows[i]),
            ),
          );
        },
      )),
    );
  }
}

class _NoTickets extends StatelessWidget {
  const _NoTickets();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.accentSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.accent,
                size: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('No tickets yet', style: AppTextStyles.titleMd),
            const SizedBox(height: 6),
            Text(
              'When you raise something with us from Help & Support, the '
              'conversation lives here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 220,
              child: AppButton(
                label: 'Get help',
                onTap: () => context.push(AppRoutes.help),
              ),
            ),
          ],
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
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The dot is resolved per card rather than up front: it reads from
          // local storage, and a list of tickets should not wait on it.
          FutureBuilder<bool>(
            future: SupportReadMarks.hasUnread(ticket),
            builder: (context, snap) => Container(
              margin: const EdgeInsets.only(top: 6, right: 10),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: snap.data == true
                    ? AppColors.accent
                    : Colors.transparent,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.subject,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _StatusChip(status: ticket.status),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _when(ticket.lastMessageAt ?? ticket.createdAt),
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ],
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

class _StatusChip extends StatelessWidget {
  final TicketStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      TicketStatus.open => (AppColors.accent, AppColors.accentSurface),
      TicketStatus.inProgress => (AppColors.primary, AppColors.primarySurface),
      TicketStatus.resolved => (AppColors.success, AppColors.successSurface),
      TicketStatus.closed => (AppColors.textTertiary, AppColors.surfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.labelMd.copyWith(
          fontSize: 10.5,
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
