import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/notifications/notification_type.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/notifications_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  String _timeLabel(DateTime? at) {
    if (at == null) return '';
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat('d MMM').format(at);
  }

  /// The heading a notification is filed under, by calendar day.
  String _groupLabel(DateTime? at) {
    if (at == null) return 'Earlier';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(at.year, at.month, at.day);
    final days = today.difference(day).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return 'This week';
    return 'Earlier';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    final unread = notifAsync.valueOrNull?.where((n) => !n.read).length ?? 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        // The back button is laid out here rather than by the bar so it can
        // carry its own key; the shift cancels the bar's title inset so it
        // sits exactly where the bar would put it.
        showBack: false,
        titleWidget: Transform.translate(
          offset: const Offset(-AppSpacing.xs, 0),
          child: Row(
            children: [
              const HhBackButton(key: Key('notifications_backButton')),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Notifications',
                      style: AppTextStyles.titleLg,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (unread > 0)
                      Text(
                        '$unread unread',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const Key('notifications_mark_all_read_btn'),
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),
            child: Text(
              'Mark all read',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12.5,
                color: AppColors.accentDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: AsyncStateView<List<AppNotification>>(
        value: notifAsync,
        onRetry: () => ref.read(notificationsProvider.notifier).refresh(),
        isEmpty: (l) => l.isEmpty,
        emptyIcon: Icons.notifications_none_rounded,
        emptyTitle: 'No notifications yet',
        emptyMessage:
            "You're all caught up. We'll let you know when something new arrives.",
        loading: (_) => const _NotificationsSkeleton(),
        data: (items) {
          // Consecutive notifications that share a day heading form a group;
          // the order (and each item's index) is the feed's own.
          final groups = <(String, List<int>)>[];
          for (var i = 0; i < items.length; i++) {
            final label = _groupLabel(items[i].createdAt);
            if (groups.isEmpty || groups.last.$1 != label) {
              groups.add((label, <int>[]));
            }
            groups.last.$2.add(i);
          }
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
            child: RevealScope(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
                ),
                children: [
                  for (var g = 0; g < groups.length; g++)
                    Reveal(
                      index: math.min(g, 8),
                      child: HhListGroup(
                        header: groups[g].$1,
                        margin: EdgeInsets.only(
                          bottom: g < groups.length - 1 ? AppSpacing.xxl : 0,
                        ),
                        children: [
                          for (final i in groups[g].$2)
                            _NotificationRow(
                              tileKey: Key('notifications_item_${i}_tile'),
                              notification: items[i],
                              time: _timeLabel(items[i].createdAt),
                              onTap: () {
                                final n = items[i];
                                ref
                                    .read(notificationsProvider.notifier)
                                    .markRead(n.id);
                                if (n.deepLink != null &&
                                    n.deepLink!.isNotEmpty) {
                                  context.push(n.deepLink!);
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One notification: a tinted icon tile for its type, the title with its
/// relative time, and the message. Unread rows sit on a warm tint with a
/// small gold dot.
class _NotificationRow extends StatelessWidget {
  final Key tileKey;
  final AppNotification notification;
  final String time;
  final VoidCallback onTap;
  const _NotificationRow({
    required this.tileKey,
    required this.notification,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final style = NotificationTypes.styleFor(n.type);
    final unread = !n.read;
    return PressableScale(
      pressedScale: 0.985,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          key: tileKey,
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          color: unread ? AppColors.tintUnread : AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md + 2,
            AppSpacing.lg,
            AppSpacing.md + 2,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: style.tint,
                  borderRadius: BorderRadius.circular(AppRadius.md - 2),
                ),
                child: Icon(style.icon, color: style.color, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: AppTextStyles.labelLg.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Padding(
                          padding: const EdgeInsets.only(top: 1.5),
                          child: Text(
                            time,
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      n.body,
                      style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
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

/// The list's shape in shimmer: a heading and a white group of rows.
class _NotificationsSkeleton extends StatelessWidget {
  const _NotificationsSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget row() => const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HhShimmerBox(
            width: 40,
            height: 40,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md - 2)),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(width: 150, height: 12),
                SizedBox(height: AppSpacing.sm),
                HhShimmerBox(height: 10),
                SizedBox(height: 6),
                HhShimmerBox(width: 120, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        0,
      ),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
          child: HhShimmerBox(width: 52, height: 10),
        ),
        HhListGroup(children: [for (var i = 0; i < 5; i++) row()]),
      ],
    );
  }
}
