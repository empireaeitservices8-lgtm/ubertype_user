import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/services/fcm_service.dart';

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
    if (s.driverArrived) {
      _isDriverArrived = true;
      etaText = 'Driver arrived';
    }
    _fcmSub = FcmService.instance.onMessageStream.listen(_onFcmMessage);
  }

  bool _isDriverArrived = false;
  bool get isDriverArrived => _isDriverArrived;

  String get arrivalHeading =>
      _isDriverArrived ? 'Driver arrived' : 'Driver is on the way';

  String etaText = 'Driver assigned';
  String pinCode = '';
  String driverInitial = 'D';
  String driverName = '';
  String ratingAndTrips = '';
  String vehicleInfo = '';
  String pickupAddress = '';
  String dropoffAddress = '';

  Timer? _pollTimer;
  StreamSubscription<RemoteMessage>? _fcmSub;
  VoidCallback? _onTripStarted;
  VoidCallback? _onTripCompleted;
  bool _isPollingRequest = false;

  void _onFcmMessage(RemoteMessage message) {
    final msgRideId = FcmService.extractRideId(message);
    final activeRideId = BookingSession.instance.activeRideId;
    if (msgRideId != null && activeRideId != null && msgRideId != activeRideId) {
      return;
    }

    if (FcmService.isTripCompletedNotification(message)) {
      BookingSession.instance.tripCompleted = true;
      stopPolling();
      _onTripCompleted?.call();
      return;
    }

    if (FcmService.isTripStartedNotification(message)) {
      BookingSession.instance.tripStarted = true;
      stopPolling();
      _onTripStarted?.call();
      return;
    }

    if (FcmService.isDriverArrivedNotification(message)) {
      _markDriverArrived();
      fetchRideDetails();
    }
  }

  void _markDriverArrived() {
    _isDriverArrived = true;
    etaText = 'Driver arrived';
    BookingSession.instance
      ..driverArrived = true
      ..driverEtaText = 'Driver arrived';
    notifyListeners();
  }

  void startPolling({
    required ValueChanged<BookedRideModel> onStatusUpdate,
    VoidCallback? onTripStarted,
    VoidCallback? onTripCompleted,
    ValueChanged<String>? onError,
  }) {
    _onTripStarted = onTripStarted;
    _onTripCompleted = onTripCompleted;
    if (BookingSession.instance.tripCompleted) {
      stopPolling();
      onTripCompleted?.call();
      return;
    }
    if (BookingSession.instance.tripStarted) {
      stopPolling();
      onTripStarted?.call();
      return;
    }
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
          if (ride.isDriverArrived) {
            _isDriverArrived = true;
            BookingSession.instance.driverArrived = true;
          }
          if (_isDriverArrived) {
            etaText = 'Driver arrived';
          } else if (ride.etaText.isNotEmpty) {
            etaText = ride.etaText;
          }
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
    _fcmSub?.cancel();
    stopPolling();
    super.dispose();
  }
}
