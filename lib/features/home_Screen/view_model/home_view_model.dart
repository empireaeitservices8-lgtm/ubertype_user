import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class RideCategoryItem {
  final String label;
  final IconData icon;

  const RideCategoryItem({required this.label, required this.icon});
}

class QuickPlaceItem {
  final String label;
  final IconData icon;

  const QuickPlaceItem({required this.label, required this.icon});
}

class HomeViewModel extends ViewModel {
  int _selectedRideIndex = 0;
  int get selectedRideIndex => _selectedRideIndex;

  bool _hasUnreadNotifications = true;
  bool get hasUnreadNotifications => _hasUnreadNotifications;

  String _scheduleLabel = 'Now';
  String get scheduleLabel => _scheduleLabel;

  final List<QuickPlaceItem> quickPlaces = const [
    QuickPlaceItem(label: 'Home', icon: Icons.home_outlined),
    QuickPlaceItem(label: 'Work', icon: Icons.work_outline_rounded),
    QuickPlaceItem(label: 'Saved', icon: Icons.favorite_border_rounded),
  ];

  final List<RideCategoryItem> rideCategories = const [
    RideCategoryItem(label: 'Go', icon: Icons.directions_car_outlined),
    RideCategoryItem(label: 'Premium', icon: Icons.workspace_premium_outlined),
    RideCategoryItem(label: 'Auto', icon: Icons.electric_rickshaw_outlined),
    RideCategoryItem(label: 'Bike', icon: Icons.two_wheeler_outlined),
  ];

  void selectRideCategory(int index) {
    if (_selectedRideIndex == index) return;
    _selectedRideIndex = index;
    notifyListeners();
  }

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
