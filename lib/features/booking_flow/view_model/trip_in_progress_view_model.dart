import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/services/fcm_service.dart';

class TripInProgressViewModel extends ViewModel {
  final BookingRepository _repository;

  TripInProgressViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository() {
    final s = BookingSession.instance;
    destinationTitle = s.dropoffAddress.isNotEmpty
        ? 'Heading to ${s.dropoffAddress}'
        : 'Trip in progress';
    driverName = s.driverName;
    driverInitial = driverName.isNotEmpty ? driverName[0].toUpperCase() : 'D';
    driverHeader = s.driverName;
    vehicleAndRating = [s.driverVehicle, s.driverRating]
        .where((e) => e.trim().isNotEmpty)
        .join(' · ');
    _fcmSub = FcmService.instance.onMessageStream.listen(_onFcmMessage);
  }

  String destinationTitle = 'Trip in progress';
  String arrivalTime = '';
  String remainingTime = '';
  String remainingDistance = '';
  double progress = 0.0;
  String driverName = '';
  String driverInitial = 'D';
  String driverHeader = '';
  String vehicleAndRating = '';

  Timer? _pollTimer;
  StreamSubscription<RemoteMessage>? _fcmSub;
  ValueChanged<BookedRideModel>? _onStatusUpdate;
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

    await fetchRideDetails(force: true, onStatusUpdate: _onStatusUpdate);

    if (FcmService.isTripCompletedNotification(message)) {
      BookingSession.instance.tripCompleted = true;
      stopPolling();
      _onTripCompleted?.call();
    }
  }

  void startPolling({
    required ValueChanged<BookedRideModel> onStatusUpdate,
    VoidCallback? onTripCompleted,
    ValueChanged<String>? onError,
  }) {
    _onStatusUpdate = onStatusUpdate;
    _onTripCompleted = onTripCompleted;
    if (BookingSession.instance.tripCompleted) {
      stopPolling();
      onTripCompleted?.call();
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
    try {
      await _repository.getRideStatus(
        rideId: rideId,
        onSuccess: (ride) {
          destinationTitle = ride.dropoffAddress.isNotEmpty
              ? 'Heading to ${ride.dropoffAddress}'
              : 'Trip in progress';
          arrivalTime = ride.etaText;
          remainingTime =
              ride.durationMin > 0 ? '${ride.durationMin} min' : ride.etaText;
          remainingDistance = ride.distanceKm.isNotEmpty
              ? '${ride.distanceKm} km'
              : '';
          driverName = ride.driverName;
          driverInitial = ride.driverInitial;
          driverHeader = ride.driverName;
          vehicleAndRating = [ride.vehicleInfo, ride.ratingAndTrips]
              .where((e) => e.trim().isNotEmpty)
              .join(' · ');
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
          if (err.message.trim().isNotEmpty) {
            onError?.call(err.message.trim());
          }
        },
      );
    } catch (_) {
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
