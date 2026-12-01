import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class SavedPlaceItem {
  final String label;
  final String address;
  final IconData icon;

  const SavedPlaceItem({
    required this.label,
    required this.address,
    required this.icon,
  });
}

class SavedPlacesViewModel extends ViewModel {
  final List<SavedPlaceItem> _savedPlaces = [
    const SavedPlaceItem(
      label: 'Home',
      address: '12 Palm Street, Green Park',
      icon: Icons.home_outlined,
    ),
    const SavedPlaceItem(
      label: 'Work',
      address: 'Tech Park, Block B',
      icon: Icons.work_outline_rounded,
    ),
    const SavedPlaceItem(
      label: 'Gym',
      address: 'FitZone, Lake Road',
      icon: Icons.favorite_border_rounded,
    ),
  ];

  final List<SavedPlaceItem> recentPlaces = const [
    SavedPlaceItem(
      label: 'Central Mall',
      address: 'Downtown',
      icon: Icons.access_time_rounded,
    ),
    SavedPlaceItem(
      label: 'City Hospital',
      address: 'Medical Avenue',
      icon: Icons.access_time_rounded,
    ),
  ];

  List<SavedPlaceItem> get savedPlaces => List.unmodifiable(_savedPlaces);

  void addPlace({required String label, required String address}) {
    final trimmedLabel = label.trim();
    final trimmedAddress = address.trim();
    if (trimmedLabel.isEmpty || trimmedAddress.isEmpty) return;
    _savedPlaces.add(
      SavedPlaceItem(
        label: trimmedLabel,
        address: trimmedAddress,
        icon: Icons.location_on_outlined,
      ),
    );
    notifyListeners();
  }
}
