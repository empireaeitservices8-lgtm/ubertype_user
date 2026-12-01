import 'package:flutter/material.dart';
import 'package:zipo_user/providers/view_model.dart';

class DestinationPlace {
  final String name;
  final String address;
  final String distance;
  final bool isRecent;

  const DestinationPlace({
    required this.name,
    required this.address,
    required this.distance,
    required this.isRecent,
  });
}

class SearchDestinationViewModel extends ViewModel {
  final TextEditingController pickupController =
      TextEditingController(text: 'Current location');
  final TextEditingController destinationController = TextEditingController();
  final List<TextEditingController> stopControllers = [];

  final List<DestinationPlace> _allPlaces = const [
    DestinationPlace(
      name: 'Central Mall',
      address: 'Downtown, Main Road',
      distance: '4.2 km',
      isRecent: true,
    ),
    DestinationPlace(
      name: 'Tech Park, Block B',
      address: 'Industrial Area',
      distance: '6.8 km',
      isRecent: true,
    ),
    DestinationPlace(
      name: 'City Hospital',
      address: 'Medical Avenue',
      distance: '3.1 km',
      isRecent: true,
    ),
    DestinationPlace(
      name: 'Railway Station',
      address: 'Station Road',
      distance: '9.4 km',
      isRecent: false,
    ),
    DestinationPlace(
      name: 'Beach Road',
      address: 'Seafront',
      distance: '12.0 km',
      isRecent: false,
    ),
  ];

  String _query = '';
  DestinationPlace? _selectedPlace;
  DestinationPlace? get selectedPlace => _selectedPlace;

  List<DestinationPlace> get filteredPlaces {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allPlaces;
    return _allPlaces
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q),
        )
        .toList();
  }

  void onDestinationChanged(String value) {
    _query = value;
    notifyListeners();
  }

  void selectPlace(DestinationPlace place) {
    _selectedPlace = place;
    destinationController.text = place.name;
    destinationController.selection = TextSelection.fromPosition(
      TextPosition(offset: place.name.length),
    );
    _query = '';
    notifyListeners();
  }

  void swapLocations() {
    final temp = pickupController.text;
    pickupController.text = destinationController.text;
    destinationController.text = temp;
    _query = '';
    notifyListeners();
  }

  void addStop() {
    if (stopControllers.length >= 2) return;
    stopControllers.add(TextEditingController());
    notifyListeners();
  }

  void removeStop(int index) {
    if (index < 0 || index >= stopControllers.length) return;
    stopControllers[index].dispose();
    stopControllers.removeAt(index);
    notifyListeners();
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    for (final controller in stopControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
