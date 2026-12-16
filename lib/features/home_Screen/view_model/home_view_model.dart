import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

enum HomeQuickActionType {
  bookRide,
  wallet,
  safetyToolkit,
}

class HomeQuickActionItem {
  final HomeQuickActionType type;
  final String label;
  final IconData icon;

  const HomeQuickActionItem({
    required this.type,
    required this.label,
    required this.icon,
  });
}

class QuickPlaceItem {
  final String label;
  final IconData icon;

  const QuickPlaceItem({required this.label, required this.icon});
}

class HomeViewModel extends ViewModel {
  bool _hasUnreadNotifications = false;
  bool get hasUnreadNotifications => _hasUnreadNotifications;

  String _scheduleLabel = 'Now';
  String get scheduleLabel => _scheduleLabel;

  final List<QuickPlaceItem> quickPlaces = const [
    QuickPlaceItem(label: 'Home', icon: Icons.home_outlined),
    QuickPlaceItem(label: 'Work', icon: Icons.work_outline_rounded),
    QuickPlaceItem(label: 'Saved', icon: Icons.favorite_border_rounded),
  ];

  final List<HomeQuickActionItem> quickActions = const [
    HomeQuickActionItem(
      type: HomeQuickActionType.bookRide,
      label: 'Book ride',
      icon: Icons.directions_car_outlined,
    ),
    HomeQuickActionItem(
      type: HomeQuickActionType.wallet,
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
    ),
    HomeQuickActionItem(
      type: HomeQuickActionType.safetyToolkit,
      label: 'Safety',
      icon: Icons.shield_outlined,
    ),
  ];

  void toggleSchedule() {
    _scheduleLabel = _scheduleLabel == 'Now' ? 'Later' : 'Now';
    notifyListeners();
  }

  void markNotificationsRead() {
    if (!_hasUnreadNotifications) return;
    _hasUnreadNotifications = false;
    notifyListeners();
  }
}
