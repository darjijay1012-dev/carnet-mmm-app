import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Presentation for a notification type: the leading icon, its colour, and the
/// tint behind it.
class NotificationTypeStyle {
  const NotificationTypeStyle({
    required this.icon,
    required this.color,
    required this.tint,
  });

  final IconData icon;
  final Color color;
  final Color tint;
}

/// Icon/tint mapping for notification types.
///
/// **Source of truth is the backend**: `NOTIFICATION_TYPES` in
/// `carnet_mmm_backend/src/modules/notification/notification.model.js`.
/// Keep this map in step with it when types are added there.
///
/// Deliberately a lookup with a fallback rather than a Dart `enum` or a
/// `switch` over sealed values: a backend deployed ahead of the app store
/// rollout will send types this build has never heard of, and an installed app
/// must render those as a plain bell rather than throw. Adding a type to the
/// backend must never require an app release.
class NotificationTypes {
  const NotificationTypes._();

  /// Shown for any type not listed below, including types added to the backend
  /// after this app version shipped. Never remove this.
  static const NotificationTypeStyle fallback = NotificationTypeStyle(
    icon: Icons.notifications_none_rounded,
    color: AppColors.accent,
    tint: AppColors.tintCream,
  );

  static const Map<String, NotificationTypeStyle> _styles = {
    // --- bulk requests (received, quote ready, invoice sent, paid…) ---
    'bulk_request': NotificationTypeStyle(
      icon: Icons.inventory_2_outlined,
      color: AppColors.accent,
      tint: AppColors.accentLight,
    ),
    // --- order lifecycle ---
    'order_placed': NotificationTypeStyle(
      icon: Icons.receipt_long_outlined,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'order_confirmed': NotificationTypeStyle(
      icon: Icons.check_circle_outline_rounded,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'order_packed': NotificationTypeStyle(
      icon: Icons.inventory_2_outlined,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'order_dispatched': NotificationTypeStyle(
      icon: Icons.local_shipping_outlined,
      color: AppColors.primary,
      tint: AppColors.tintSky,
    ),
    'order_out_for_delivery': NotificationTypeStyle(
      icon: Icons.delivery_dining_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentSurface,
    ),
    'order_delivered': NotificationTypeStyle(
      icon: Icons.task_alt_rounded,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'order_cancelled': NotificationTypeStyle(
      icon: Icons.cancel_outlined,
      color: AppColors.error,
      tint: AppColors.errorSurface,
    ),

    // --- payments & refunds ---
    'payment_success': NotificationTypeStyle(
      icon: Icons.verified_outlined,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'payment_failed': NotificationTypeStyle(
      icon: Icons.error_outline_rounded,
      color: AppColors.error,
      tint: AppColors.errorSurface,
    ),
    'refund_processed': NotificationTypeStyle(
      icon: Icons.currency_rupee_rounded,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),

    // --- returns ---
    'return_requested': NotificationTypeStyle(
      icon: Icons.assignment_return_outlined,
      color: AppColors.warning,
      tint: AppColors.warningSurface,
    ),
    'return_approved': NotificationTypeStyle(
      icon: Icons.assignment_turned_in_outlined,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'return_rejected': NotificationTypeStyle(
      icon: Icons.assignment_late_outlined,
      color: AppColors.error,
      tint: AppColors.errorSurface,
    ),
    'refund_initiated': NotificationTypeStyle(
      icon: Icons.currency_rupee_rounded,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'return_pickup_scheduled': NotificationTypeStyle(
      icon: Icons.local_shipping_outlined,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'return_picked': NotificationTypeStyle(
      icon: Icons.local_shipping_outlined,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'return_received': NotificationTypeStyle(
      icon: Icons.inventory_2_outlined,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),

    // --- marketing ---
    'coupon_new': NotificationTypeStyle(
      icon: Icons.confirmation_number_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentLight,
    ),
    'promotion': NotificationTypeStyle(
      icon: Icons.local_offer_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentLight,
    ),
    'cart_reminder': NotificationTypeStyle(
      icon: Icons.shopping_cart_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentSurface,
    ),

    // --- marketing automation (backend src/jobs/*) ---
    'price_drop': NotificationTypeStyle(
      icon: Icons.trending_down_rounded,
      color: AppColors.success,
      tint: AppColors.successSurface,
    ),
    'back_in_stock': NotificationTypeStyle(
      icon: Icons.inventory_outlined,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'new_arrivals': NotificationTypeStyle(
      icon: Icons.auto_awesome_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentLight,
    ),
    'coupon_expiring': NotificationTypeStyle(
      icon: Icons.timer_outlined,
      color: AppColors.warning,
      tint: AppColors.warningSurface,
    ),
    'deal_digest': NotificationTypeStyle(
      icon: Icons.local_fire_department_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentSurface,
    ),
    'flash_sale': NotificationTypeStyle(
      icon: Icons.bolt_rounded,
      color: AppColors.accentDark,
      tint: AppColors.accentLight,
    ),
    'win_back': NotificationTypeStyle(
      icon: Icons.favorite_outline_rounded,
      color: AppColors.accentDark,
      tint: AppColors.accentSurface,
    ),
    'birthday': NotificationTypeStyle(
      icon: Icons.cake_outlined,
      color: AppColors.accentDark,
      tint: AppColors.accentLight,
    ),
    'reorder_reminder': NotificationTypeStyle(
      icon: Icons.replay_rounded,
      color: AppColors.primary,
      tint: AppColors.primarySurface,
    ),
    'review_request': NotificationTypeStyle(
      icon: Icons.star_outline_rounded,
      color: AppColors.warning,
      tint: AppColors.warningSurface,
    ),

    // --- system ---
    'system': NotificationTypeStyle(
      icon: Icons.info_outline_rounded,
      color: AppColors.textSecondary,
      tint: AppColors.surfaceVariant,
    ),
  };

  /// Style for [type]. Unknown, empty, and null types resolve to [fallback].
  static NotificationTypeStyle styleFor(String? type) {
    if (type == null || type.isEmpty) return fallback;
    return _styles[type] ?? fallback;
  }

  /// Whether this build recognises [type]. Useful for debug logging when the
  /// backend starts sending something new.
  static bool isKnown(String? type) =>
      type != null && _styles.containsKey(type);
}
