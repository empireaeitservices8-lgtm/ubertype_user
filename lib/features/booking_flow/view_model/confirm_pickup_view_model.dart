import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class ConfirmPickupViewModel extends ViewModel {
  final BookingRepository _repository;

  ConfirmPickupViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository(),
        _pickupTitle = BookingSession.instance.pickupAddress;

  String _pickupTitle;
  String get pickupTitle => _pickupTitle;

  String _pickupSubtitle = 'Checking nearby drivers...';
  String get pickupSubtitle => _pickupSubtitle;

  List<NearbyDriverModel> _nearbyDrivers = [];
  List<NearbyDriverModel> get nearbyDrivers => List.unmodifiable(_nearbyDrivers);

  Future<void> fetchNearbyDrivers({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getNearbyDrivers(
        lat: BookingSession.instance.pickupLat,
        lng: BookingSession.instance.pickupLng,
        onSuccess: (drivers) {
          _nearbyDrivers = drivers;
          if (drivers.isEmpty) {
            _pickupSubtitle = 'Drivers will be assigned nearby';
          } else {
            final minEta = drivers
                .map((d) => d.etaMinutes)
                .reduce((a, b) => a < b ? a : b);
            _pickupSubtitle =
                '${drivers.length} ${drivers.length == 1 ? 'driver' : 'drivers'} nearby · $minEta min away';
          }
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          _pickupSubtitle = 'Pickup spot ready';
          notifyListeners();
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load nearby drivers.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      _pickupSubtitle = 'Pickup spot ready';
      notifyListeners();
      if (!errorHandled) {
        onError?.call('Failed to load nearby drivers.');
      }
    } finally {
      isLoading = false;
    }
  }

  void setPickup({required String title, String? subtitle}) {
    _pickupTitle = title;
    BookingSession.instance.pickupAddress = title;
    if (subtitle != null) _pickupSubtitle = subtitle;
    notifyListeners();
  }

  void recenterToCurrentSpot({ValueChanged<String>? onError}) {
    _pickupTitle = BookingSession.instance.pickupAddress;
    notifyListeners();
    fetchNearbyDrivers(onError: onError);
  }
}
