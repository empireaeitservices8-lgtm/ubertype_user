import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/booking_flow/model/booking_models.dart'
    show DestinationPlace;

class SearchDestinationViewModel extends ViewModel {
  final BookingRepository _repository;

  SearchDestinationViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  final TextEditingController pickupController =
      TextEditingController(text: BookingSession.instance.pickupAddress);
  final TextEditingController destinationController = TextEditingController();
  final List<TextEditingController> stopControllers = [];

  List<DestinationPlace> _places = [];
  DestinationPlace? _selectedPlace;
  DestinationPlace? get selectedPlace => _selectedPlace;

  Timer? _debounce;

  bool _isFetchingLocation = false;
  bool get isFetchingLocation => _isFetchingLocation;

  List<DestinationPlace> get filteredPlaces => List.unmodifiable(_places);

  Future<void> fetchCurrentLocation({ValueChanged<String>? onError}) async {
    if (_isFetchingLocation) return;
    _isFetchingLocation = true;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        onError?.call('Please enable location services (GPS)');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        onError?.call('Location permission is required to detect pickup');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      String resolvedAddress =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = <String>[
            if ((p.name ?? '').trim().isNotEmpty &&
                !(p.name ?? '').contains('+'))
              p.name!.trim(),
            if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
            if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
          ];
          final uniqueParts = <String>[];
          for (final part in parts) {
            if (!uniqueParts.contains(part)) uniqueParts.add(part);
          }
          if (uniqueParts.isNotEmpty) {
            resolvedAddress = uniqueParts.join(', ');
          }
        }
      } catch (_) {}

      pickupController.text = resolvedAddress;
      BookingSession.instance
        ..pickupAddress = resolvedAddress
        ..pickupLat = position.latitude.toStringAsFixed(6)
        ..pickupLng = position.longitude.toStringAsFixed(6);
      notifyListeners();
    } catch (_) {
      onError?.call('Unable to detect current location');
    } finally {
      _isFetchingLocation = false;
      notifyListeners();
    }
  }

  Future<void> searchPlaces({
    String query = '',
    ValueChanged<String>? onError,
  }) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.searchPlaces(
        query: query,
        onSuccess: (items) {
          _places = items;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to search places.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to search places.');
      }
    } finally {
      isLoading = false;
    }
  }

  void onDestinationChanged(String value, {ValueChanged<String>? onError}) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      searchPlaces(query: value, onError: onError);
    });
  }

  void selectPlace(DestinationPlace place) {
    _selectedPlace = place;
    destinationController.text = place.name;
    destinationController.selection = TextSelection.fromPosition(
      TextPosition(offset: place.name.length),
    );
    BookingSession.instance
      ..pickupAddress = pickupController.text.trim().isNotEmpty
          ? pickupController.text.trim()
          : BookingSession.instance.pickupAddress
      ..dropoffAddress = place.name
      ..dropoffLat = place.lat
      ..dropoffLng = place.lng;
    notifyListeners();
  }

  void swapLocations() {
    final temp = pickupController.text;
    pickupController.text = destinationController.text;
    destinationController.text = temp;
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
    _debounce?.cancel();
    pickupController.dispose();
    destinationController.dispose();
    for (final controller in stopControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
