import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';

class _Notif {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final bool unread;
  const _Notif({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.time,
    this.unread = false,
  });
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _items = [
    _Notif(
      icon: Icons.inventory_2_outlined,
      tint: AppColors.tintMint,
      iconColor: AppColors.success,
      title: 'Order #HH-028491 dispatched',
      body: 'Your order has been picked up by our delivery partner.',
      time: '2h ago',
      unread: true,
    ),
    _Notif(
      icon: Icons.local_offer_outlined,
      tint: AppColors.tintCream,
      iconColor: AppColors.accent,
      title: 'Flash Sale on Art Supplies',
      body: 'Up to 40% off on watercolours, sketch pens & drawing books today only.',
      time: '6h ago',
      unread: true,
    ),
    _Notif(
      icon: Icons.inventory_2_outlined,
      tint: AppColors.tintMint,
      iconColor: AppColors.success,
      title: 'Order Delivered',
      body: 'Order #HH-028201 was delivered. Rate your experience.',
      time: 'Yesterday',
    ),
    _Notif(
      icon: Icons.notifications_none_rounded,
      tint: AppColors.tintLilac,
      iconColor: AppColors.primary,
      title: 'New address added',
      body: 'Office address saved successfully to your profile.',
      time: '2 days ago',
    ),
    _Notif(
      icon: Icons.local_offer_outlined,
      tint: AppColors.tintCream,
      iconColor: AppColors.accent,
      title: 'Coupon BACK20 Expires Soon',
      body: '20% off coupon expires in 2 days. Use it before checkout.',
      time: '3 days ago',
    ),
    _Notif(
      icon: Icons.inventory_2_outlined,
      tint: AppColors.tintMint,
      iconColor: AppColors.success,
      title: 'Order Confirmed',
      body: 'Order #HH-028201 was confirmed and will be packed soon.',
      time: '4 days ago',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Notifications', style: AppTextStyles.titleLg),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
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
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final n = _items[i];
          return Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: 14),
            decoration: BoxDecoration(
              color: n.unread ? AppColors.tintUnread : Colors.transparent,
              border: Border(
                left: BorderSide(
                  color: n.unread ? AppColors.accent : Colors.transparent,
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
                    color: n.tint,
                    borderRadius:
                        BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(n.icon, color: n.iconColor, size: 20),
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
                            n.time,
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11),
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
          );
        },
      ),
    );
  }
}
