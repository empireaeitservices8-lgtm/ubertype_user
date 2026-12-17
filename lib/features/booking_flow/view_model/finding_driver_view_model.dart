import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/services/fcm_service.dart';

class FindingDriverViewModel extends ViewModel {
  final BookingRepository _repository;

  FindingDriverViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository() {
    final session = BookingSession.instance;
    rideName = session.rideName;
    paymentAndPickup = [
      if (session.paymentMethodType.isNotEmpty)
        session.paymentMethodType.toUpperCase(),
      if (session.pickupAddress.isNotEmpty) session.pickupAddress,
    ].join(' · ');
    fare = session.estimatedFare;
    _fcmSub = FcmService.instance.onMessageStream.listen(_onFcmMessage);
  }

  String rideName = '';
  String paymentAndPickup = '';
  String fare = '₹0';
  String statusLabel = 'Searching for nearby drivers...';

  int? nearbyRequestId;
  String nearbyStatus = '';
  int notifiedCount = 0;
  int? expiresInSeconds;

  List<NearbyDriverModel> _nearbyDrivers = [];
  List<NearbyDriverModel> get nearbyDrivers =>
      List.unmodifiable(_nearbyDrivers);

  bool _isCancelling = false;
  bool get isCancelling => _isCancelling;

  Timer? _pollTimer;
  StreamSubscription<RemoteMessage>? _fcmSub;
  ValueChanged<BookedRideModel>? _onDriverAssigned;
  VoidCallback? _onCancelled;
  ValueChanged<String>? _onError;
  bool _isPollingRequest = false;
  bool _isFetchingNearby = false;

  void _onFcmMessage(RemoteMessage message) {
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

    if (_onDriverAssigned != null && _onCancelled != null) {
      _checkStatus(
        force: true,
        onDriverAssigned: _onDriverAssigned!,
        onCancelled: _onCancelled!,
        onError: _onError,
      );
    }
  }

  void startPolling({
    required ValueChanged<BookedRideModel> onDriverAssigned,
    required VoidCallback onCancelled,
    ValueChanged<String>? onError,
  }) {
    _onDriverAssigned = onDriverAssigned;
    _onCancelled = onCancelled;
    _onError = onError;
    _pollTimer?.cancel();
    fetchNearbyDrivers(
      onDriverAssigned: onDriverAssigned,
      onCancelled: onCancelled,
    );
    _checkStatus(
      onDriverAssigned: onDriverAssigned,
      onCancelled: onCancelled,
      onError: onError,
    );
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      fetchNearbyDrivers(
        onDriverAssigned: onDriverAssigned,
        onCancelled: onCancelled,
      );
      _checkStatus(
        onDriverAssigned: onDriverAssigned,
        onCancelled: onCancelled,
        onError: onError,
      );
    });
  }

  Future<void> fetchNearbyDrivers({
    ValueChanged<BookedRideModel>? onDriverAssigned,
    VoidCallback? onCancelled,
    ValueChanged<String>? onError,
  }) async {
    if (_isFetchingNearby || _isCancelling) return;
    _isFetchingNearby = true;
    try {
      final session = BookingSession.instance;
      await _repository.getNearbyDriversResponse(
        lat: session.pickupLat,
        lng: session.pickupLng,
        onSuccess: (res) {
          nearbyRequestId = res.requestId;
          nearbyStatus = res.status;
          notifiedCount = res.notifiedCount;
          expiresInSeconds = res.expiresInSeconds;
          _nearbyDrivers = res.drivers;
          statusLabel = _buildStatusLabel(res);
          notifyListeners();

          if (res.isCancelled) {
            stopPolling();
            session.resetRide();
            onCancelled?.call();
            return;
          }

          if (res.isAccepted) {
            stopPolling();
            final driver = res.acceptedDriver ??
                (res.drivers.isNotEmpty ? res.drivers.first : null);
            if (res.rideId != null && res.rideId! > 0) {
              session.activeRideId = res.rideId;
            }
            if (driver != null) {
              session
                ..driverName = driver.name
                ..driverVehicle = driver.vehicle
                ..driverRating = driver.ratingAndTrips
                ..driverEtaText = driver.etaMinutes > 0
                    ? 'Arriving in ${driver.etaMinutes} min'
                    : 'Driver is on the way'
                ..driverPin = driver.pinCode
                ..driverPhone = driver.phoneNumber;
            }
            onDriverAssigned?.call(_bookedRideFromNearby(res, driver, session));
          }
        },
        onError: (err) {
          if (err.message.trim().isNotEmpty) {
            onError?.call(err.message.trim());
          }
        },
      );
    } catch (_) {
    } finally {
      _isFetchingNearby = false;
    }
  }

  BookedRideModel _bookedRideFromNearby(
    NearbyDriversResponse res,
    NearbyDriverModel? driver,
    BookingSession session,
  ) {
    final name = driver?.name ?? session.driverName;
    final cleanName = name.isNotEmpty ? name : 'Driver';
    return BookedRideModel(
      id: res.rideId ?? session.activeRideId ?? 0,
      status: res.status.isNotEmpty ? res.status : 'accepted',
      hasDriver: true,
      etaText: driver != null && driver.etaMinutes > 0
          ? 'Arriving in ${driver.etaMinutes} min'
          : 'Driver is on the way',
      pinCode: driver?.pinCode ?? session.driverPin,
      driverName: cleanName,
      driverInitial: cleanName[0].toUpperCase(),
      ratingAndTrips: driver?.ratingAndTrips ?? session.driverRating,
      vehicleInfo: driver?.vehicle ?? session.driverVehicle,
      pickupAddress: session.pickupAddress,
      dropoffAddress: session.dropoffAddress,
      fare: session.estimatedFare,
      paymentMethod: session.paymentMethodLabel.isNotEmpty
          ? session.paymentMethodLabel
          : session.paymentMethodType,
      rideName: session.rideName,
    );
  }

  String _buildStatusLabel(NearbyDriversResponse res) {
    final parts = <String>[];
    if (res.drivers.isNotEmpty) {
      parts.add(
        '${res.drivers.length} nearby ${res.drivers.length == 1 ? 'driver' : 'drivers'}',
      );
    } else if (res.status.isNotEmpty) {
      final clean = res.status.replaceAll('_', ' ');
      parts.add('${clean[0].toUpperCase()}${clean.substring(1)}');
    } else {
      parts.add('Searching');
    }

    parts.add(
      '${res.notifiedCount} ${res.notifiedCount == 1 ? 'driver' : 'drivers'} notified',
    );
    if (res.expiresInSeconds != null) {
      parts.add('${res.expiresInSeconds}s');
    }
    return parts.join(' · ');
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _checkStatus({
    bool force = false,
    required ValueChanged<BookedRideModel> onDriverAssigned,
    required VoidCallback onCancelled,
    ValueChanged<String>? onError,
  }) async {
    if ((!force && _isPollingRequest) || _isCancelling) return;
    final rideId = BookingSession.instance.activeRideId;
    if (rideId == null || rideId <= 0) return;

    _isPollingRequest = true;
    try {
      await _repository.getRideStatus(
        rideId: rideId,
        onSuccess: (ride) {
          if (ride.rideName.isNotEmpty) rideName = ride.rideName;
          final payPickup = [
            if (ride.paymentMethod.isNotEmpty) ride.paymentMethod,
            if (ride.pickupAddress.isNotEmpty) ride.pickupAddress,
          ].join(' · ');
          if (payPickup.isNotEmpty) paymentAndPickup = payPickup;
          if (ride.fare != '₹0') fare = ride.fare;
          if (ride.status.isNotEmpty &&
              nearbyStatus.isEmpty &&
              _nearbyDrivers.isEmpty) {
            statusLabel = 'Status: ${ride.status.replaceAll('_', ' ')}';
          }
          notifyListeners();

          if (ride.isCancelled) {
            stopPolling();
            BookingSession.instance.resetRide();
            onCancelled();
          } else if (!ride.isSearching) {
            stopPolling();
            BookingSession.instance
              ..driverName = ride.driverName
              ..driverVehicle = ride.vehicleInfo
              ..driverRating = ride.ratingAndTrips
              ..driverPin = ride.pinCode
              ..driverEtaText = ride.etaText
              ..driverPhone = ride.driverPhone
              ..driverArrived = ride.isDriverArrived
              ..paymentMethodLabel = ride.paymentMethod
              ..estimatedFare = ride.fare;
            onDriverAssigned(ride);
          }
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
    }
  }

  Future<void> refreshRideStatus({ValueChanged<String>? onError}) async {
    final rideId = BookingSession.instance.activeRideId;
    if (rideId == null || rideId <= 0) return;
    try {
      await _repository.getRideStatus(
        rideId: rideId,
        onSuccess: (ride) {
          if (ride.rideName.isNotEmpty) rideName = ride.rideName;
          paymentAndPickup = [
            if (ride.paymentMethod.isNotEmpty) ride.paymentMethod,
            if (ride.pickupAddress.isNotEmpty) ride.pickupAddress,
          ].join(' · ');
          fare = ride.fare;
          notifyListeners();
        },
        onError: (err) {
          if (err.message.trim().isNotEmpty) {
            onError?.call(err.message.trim());
          }
        },
      );
    } catch (_) {}
  }

  Future<bool> cancelActiveRide({ValueChanged<String>? onError}) async {
    stopPolling();
    final rideId = BookingSession.instance.activeRideId;
    if (rideId == null || rideId <= 0) return true;
    if (_isCancelling) return false;

    _isCancelling = true;
    notifyListeners();
    bool errorHandled = false;
    try {
      await _repository.cancelRide(
        rideId: rideId,
        reason: 'Cancelled by rider',
        onError: (err) {
          errorHandled = true;
          onError?.call(
            err.message.trim().isNotEmpty
                ? err.message.trim()
                : 'Failed to cancel ride.',
          );
        },
      );
      BookingSession.instance.resetRide();
      return true;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to cancel ride.');
      }
      return false;
    } finally {
      _isCancelling = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _fcmSub?.cancel();
    stopPolling();
    super.dispose();
  }
}
