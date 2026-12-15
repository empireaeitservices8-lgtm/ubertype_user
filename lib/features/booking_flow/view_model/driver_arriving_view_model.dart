import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class DriverArrivingViewModel extends ViewModel {
  final BookingRepository _repository;

  DriverArrivingViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository() {
    final s = BookingSession.instance;
    pickupAddress = s.pickupAddress;
    dropoffAddress = s.dropoffAddress;
    if (s.driverName.isNotEmpty) {
      driverName = s.driverName;
      driverInitial = s.driverName[0].toUpperCase();
    }
    if (s.driverEtaText.isNotEmpty) etaText = s.driverEtaText;
    if (s.driverPin.isNotEmpty) pinCode = s.driverPin;
    vehicleInfo = s.driverVehicle;
    ratingAndTrips = s.driverRating;
  }

  String etaText = 'Driver assigned';
  String pinCode = '';
  String driverInitial = 'D';
  String driverName = '';
  String ratingAndTrips = '';
  String vehicleInfo = '';
  String pickupAddress = '';
  String dropoffAddress = '';

  Timer? _pollTimer;
  bool _isPollingRequest = false;

  void startPolling({
    required ValueChanged<BookedRideModel> onStatusUpdate,
    ValueChanged<String>? onError,
  }) {
    _pollTimer?.cancel();
    fetchRideDetails(onError: onError, onStatusUpdate: onStatusUpdate);
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      fetchRideDetails(onError: onError, onStatusUpdate: onStatusUpdate);
    });
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> fetchRideDetails({
    ValueChanged<String>? onError,
    ValueChanged<BookedRideModel>? onStatusUpdate,
  }) async {
    if (_isPollingRequest) return;
    final rideId = BookingSession.instance.activeRideId;
    if (rideId == null || rideId <= 0) return;

    _isPollingRequest = true;
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getRideStatus(
        rideId: rideId,
        onSuccess: (ride) {
          if (ride.etaText.isNotEmpty) etaText = ride.etaText;
          if (ride.pinCode.isNotEmpty) pinCode = ride.pinCode;
          if (ride.hasDriver || driverName.isEmpty) {
            driverName = ride.driverName;
            driverInitial = ride.driverInitial;
          }
          if (ride.ratingAndTrips.isNotEmpty) {
            ratingAndTrips = ride.ratingAndTrips;
          }
          if (ride.vehicleInfo.isNotEmpty) {
            vehicleInfo = ride.vehicleInfo;
          }
          if (ride.pickupAddress.isNotEmpty) pickupAddress = ride.pickupAddress;
          if (ride.dropoffAddress.isNotEmpty) {
            dropoffAddress = ride.dropoffAddress;
          }
          BookingSession.instance
            ..driverName = ride.driverName
            ..driverVehicle = ride.vehicleInfo
            ..driverRating = ride.ratingAndTrips
            ..paymentMethodLabel = ride.paymentMethod
            ..estimatedFare = ride.fare;
          notifyListeners();
          onStatusUpdate?.call(ride);
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load driver details.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load driver details.');
      }
    } finally {
      _isPollingRequest = false;
      isLoading = false;
    }
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
