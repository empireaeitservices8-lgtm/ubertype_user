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
  ValueChanged<BookedRideModel>? _onStatusUpdate;
  VoidCallback? _onTripStarted;
  VoidCallback? _onTripCompleted;
  bool _isPollingRequest = false;

  Future<void> _onFcmMessage(RemoteMessage message) async {
    final msgRideId = FcmService.extractRideId(message);
    final activeRideId = BookingSession.instance.activeRideId;
    if ((activeRideId == null || activeRideId <= 0) &&
        msgRideId != null &&
        msgRideId > 0) {
      BookingSession.instance.activeRideId = msgRideId;
    } else if (msgRideId != null &&
        activeRideId != null &&
        msgRideId != activeRideId) {
      return;
    }

    final isCompleted = FcmService.isTripCompletedNotification(message);
    final isStarted = FcmService.isTripStartedNotification(message);
    final isArrived = FcmService.isDriverArrivedNotification(message);

    if (isArrived) {
      _markDriverArrived();
    }

    // Fetch latest ride details from GET /api/rides/<id>/ on notification.
    await fetchRideDetails(force: true, onStatusUpdate: _onStatusUpdate);

    if (isCompleted) {
      BookingSession.instance.tripCompleted = true;
      stopPolling();
      _onTripCompleted?.call();
      return;
    }

    if (isStarted) {
      BookingSession.instance.tripStarted = true;
      stopPolling();
      _onTripStarted?.call();
    }
  }

  void _markDriverArrived({String? label}) {
    _isDriverArrived = true;
    final resolvedLabel =
        (label != null && label.isNotEmpty) ? label : 'Driver arrived';
    etaText = resolvedLabel;
    BookingSession.instance
      ..driverArrived = true
      ..driverEtaText = resolvedLabel;
    notifyListeners();
  }

  void startPolling({
    required ValueChanged<BookedRideModel> onStatusUpdate,
    VoidCallback? onTripStarted,
    VoidCallback? onTripCompleted,
    ValueChanged<String>? onError,
  }) {
    _onStatusUpdate = onStatusUpdate;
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
    bool force = false,
    ValueChanged<String>? onError,
    ValueChanged<BookedRideModel>? onStatusUpdate,
  }) async {
    if (!force && _isPollingRequest) return;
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
            etaText = ride.statusLabel.isNotEmpty
                ? ride.statusLabel
                : 'Driver arrived';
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
            ..driverPhone = ride.driverPhone.isNotEmpty
                ? ride.driverPhone
                : BookingSession.instance.driverPhone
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
