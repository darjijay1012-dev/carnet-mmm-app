import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../data/notifications_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(AppNotification n) {
    final t = n.title.toLowerCase();
    if (t.contains('order') || t.contains('delivered')) {
      return Icons.inventory_2_outlined;
    }
    if (t.contains('offer') || t.contains('sale') || t.contains('coupon')) {
      return Icons.local_offer_outlined;
    }
    return Icons.notifications_none_rounded;
  }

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Semantics(
            label: 'Back',
            child: HhBackButton(key: const Key('notifications_backButton')),
          ),
        ),
        title: Text('Notifications', style: AppTextStyles.titleLg),
        actions: [
          TextButton(
            key: const Key('notifications_mark_all_read_btn'),
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
            child: Text(
              'Mark All Read',
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 12,
                color: AppColors.accent,
                fontWeight: FontWeight.w500,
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
        emptyMessage: "You're all caught up. We'll let you know when something new arrives.",
        loading: (_) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, __) => const HhShimmerBox(height: 76),
        ),
        data: (items) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final n = items[i];
              return InkWell(
                onTap: () {
                  ref.read(notificationsProvider.notifier).markRead(n.id);
                  if (n.deepLink != null && n.deepLink!.isNotEmpty) {
                    context.push(n.deepLink!);
                  }
                },
                child: Container(
                  key: Key('notifications_item_${i}_tile'),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: 14),
                  decoration: BoxDecoration(
                    color: !n.read
                        ? AppColors.tintUnread
                        : Colors.transparent,
                    border: Border(
                      left: BorderSide(
                        color: !n.read
                            ? AppColors.accent
                            : Colors.transparent,
                        width: 3,
                      ),
                      bottom: const BorderSide(
                        color: Color(0xFFEFEEEA),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.tintCream,
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(_iconFor(n),
                            color: AppColors.accent, size: 20),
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
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  _timeLabel(n.createdAt),
                                  style: AppTextStyles.bodySm
                                      .copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              n.body,
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 12.5,
                                height: 1.4,
                              ),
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
        ),
      ),
    );
  }
}
