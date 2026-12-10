import 'package:flutter/material.dart';
import 'package:zipo_user/features/profile/view/invite_friends_screen.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/booking_flow/view/payment_screen.dart';
import 'package:zipo_user/features/booking_flow/view/receipt_screen.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/providers/view_model.dart';

enum NotificationBadgeStyle { purple, amber, mint, neutral }

class AppNotificationItem {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final NotificationBadgeStyle style;
  final String targetRoute;
  bool isUnread;

  AppNotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.style,
    required this.targetRoute,
    this.isUnread = false,
  });
}

class NotificationsViewModel extends ViewModel {
  final List<AppNotificationItem> _items = [
    AppNotificationItem(
      title: 'Your receipt is ready',
      subtitle: '₹240 · Central Mall to Tech Park',
      time: '8:59 AM',
      icon: Icons.receipt_long_outlined,
      style: NotificationBadgeStyle.purple,
      targetRoute: ReceiptScreen.routeName,
      isUnread: true,
    ),
    AppNotificationItem(
      title: '30% off your next 3 rides',
      subtitle: 'Use code XLIVGO30 before 7 Dec',
      time: '8:10 AM',
      icon: Icons.local_offer_outlined,
      style: NotificationBadgeStyle.amber,
      targetRoute: OffersScreen.routeName,
      isUnread: true,
    ),
    AppNotificationItem(
      title: 'Safety tip',
      subtitle: 'Always check the PIN and plate number',
      time: 'Yesterday',
      icon: Icons.verified_user_outlined,
      style: NotificationBadgeStyle.mint,
      targetRoute: SafetyToolkitScreen.routeName,
    ),
    AppNotificationItem(
      title: 'Invite friends, earn ₹100',
      subtitle: 'Share your code and both get rewards',
      time: 'Yesterday',
      icon: Icons.card_giftcard_outlined,
      style: NotificationBadgeStyle.purple,
      targetRoute: InviteFriendsScreen.routeName,
    ),
    AppNotificationItem(
      title: 'Payment method updated',
      subtitle: 'Visa •••• 4821 is now default',
      time: '25 Nov',
      icon: Icons.credit_card_outlined,
      style: NotificationBadgeStyle.neutral,
      targetRoute: PaymentScreen.routeName,
    ),
  ];

  List<AppNotificationItem> get items => List.unmodifiable(_items);

  void markRead(int index) {
    if (index < 0 || index >= _items.length) return;
    if (!_items[index].isUnread) return;
    _items[index].isUnread = false;
    notifyListeners();
  }
}
