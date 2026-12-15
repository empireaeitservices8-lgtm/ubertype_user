import 'package:flutter/material.dart';

class SavedPlaceItem {
  final int id;
  final String label;
  final String address;
  final double? lat;
  final double? lng;
  final IconData icon;

  const SavedPlaceItem({
    this.id = 0,
    required this.label,
    required this.address,
    this.lat,
    this.lng,
    required this.icon,
  });

  factory SavedPlaceItem.fromJson(
    Map<dynamic, dynamic> json, {
    bool isRecent = false,
  }) {
    final label = (json['label'] ?? json['name'] ?? json['title'] ?? '')
        .toString()
        .trim();
    final address =
        (json['address'] ?? json['formatted_address'] ?? json['subtitle'] ?? '')
            .toString()
            .trim();
    final type = (json['place_type'] ?? json['type'] ?? label)
        .toString()
        .toLowerCase();

    return SavedPlaceItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: label.isNotEmpty ? label : 'Saved Place',
      address: address,
      lat: double.tryParse((json['lat'] ?? json['latitude'] ?? '').toString()),
      lng: double.tryParse((json['lng'] ?? json['longitude'] ?? '').toString()),
      icon: isRecent ? Icons.access_time_rounded : _iconForType(type),
    );
  }

  static IconData _iconForType(String type) {
    if (type.contains('home')) return Icons.home_outlined;
    if (type.contains('work') || type.contains('office')) {
      return Icons.work_outline_rounded;
    }
    if (type.contains('gym') || type.contains('fav')) {
      return Icons.favorite_border_rounded;
    }
    return Icons.location_on_outlined;
  }
}

class SavedPlacesData {
  final List<SavedPlaceItem> savedPlaces;
  final List<SavedPlaceItem> recentPlaces;

  const SavedPlacesData({
    required this.savedPlaces,
    required this.recentPlaces,
  });
}
