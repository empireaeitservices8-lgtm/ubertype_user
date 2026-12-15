import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/booking_flow/view/payment_screen.dart';
import 'package:zipo_user/features/booking_flow/view/receipt_screen.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/features/profile/view/invite_friends_screen.dart';

enum NotificationBadgeStyle { purple, amber, mint, neutral }

class AppNotificationItem {
  final int id;
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final NotificationBadgeStyle style;
  final String? targetRoute;
  bool isUnread;

  AppNotificationItem({
    this.id = 0,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.style,
    this.targetRoute,
    this.isUnread = false,
  });

  factory AppNotificationItem.fromJson(Map<dynamic, dynamic> json) {
    final title = (json['title'] ?? '').toString().trim();
    final subtitle =
        (json['message'] ?? json['body'] ?? json['subtitle'] ?? '')
            .toString()
            .trim();
    final type = (json['notification_type'] ?? json['type'] ?? title)
        .toString()
        .toLowerCase();
    final rawTime =
        (json['created_at'] ?? json['time'] ?? '').toString().trim();
    final isRead = json['is_read'] == true;

    return AppNotificationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: title,
      subtitle: subtitle,
      time: _formatTime(rawTime),
      icon: _iconForType(type),
      style: _styleForType(type),
      targetRoute: _routeForType(type),
      isUnread: !isRead,
    );
  }

  static String _formatTime(String raw) {
    if (raw.isEmpty) return '';
    try {
      final parsed = DateTime.parse(raw).toLocal();
      return DateFormat('d MMM · h:mm a').format(parsed);
    } catch (_) {
      return raw;
    }
  }

  static IconData _iconForType(String type) {
    if (type.contains('offer') || type.contains('promo')) {
      return Icons.local_offer_outlined;
    }
    if (type.contains('safety') || type.contains('sos')) {
      return Icons.verified_user_outlined;
    }
    if (type.contains('refer') || type.contains('invite')) {
      return Icons.card_giftcard_outlined;
    }
    if (type.contains('pay') || type.contains('wallet')) {
      return Icons.credit_card_outlined;
    }
    if (type.contains('receipt') || type.contains('ride') || type.contains('trip')) {
      return Icons.receipt_long_outlined;
    }
    return Icons.notifications_outlined;
  }

  static NotificationBadgeStyle _styleForType(String type) {
    if (type.contains('offer') || type.contains('promo')) {
      return NotificationBadgeStyle.amber;
    }
    if (type.contains('safety') || type.contains('sos')) {
      return NotificationBadgeStyle.mint;
    }
    if (type.contains('pay') || type.contains('wallet')) {
      return NotificationBadgeStyle.neutral;
    }
    return NotificationBadgeStyle.purple;
  }

  static String? _routeForType(String type) {
    if (type.contains('offer') || type.contains('promo')) {
      return OffersScreen.routeName;
    }
    if (type.contains('safety') || type.contains('sos')) {
      return SafetyToolkitScreen.routeName;
    }
    if (type.contains('refer') || type.contains('invite')) {
      return InviteFriendsScreen.routeName;
    }
    if (type.contains('pay') || type.contains('wallet')) {
      return PaymentScreen.routeName;
    }
    if (type.contains('receipt')) {
      return ReceiptScreen.routeName;
    }
    return null;
  }
}
