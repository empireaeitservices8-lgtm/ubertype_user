import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class CancelRideViewModel extends ViewModel {
  final BookingRepository _repository;

  CancelRideViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  int _selectedIndex = 1; // "Changed my mind" selected by default
  int get selectedIndex => _selectedIndex;

  final List<String> reasons = const [
    'Driver is too far away',
    'Changed my mind',
    'Wrong pickup location',
    'Driver asked me to cancel',
    'Other reason',
  ];

  String get selectedReason => reasons[_selectedIndex];

  void selectReason(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  Future<String?> cancelRide({ValueChanged<String>? onError}) async {
    if (isLoading) return null;
    final rideId = BookingSession.instance.activeRideId;
    if (rideId == null || rideId <= 0) {
      BookingSession.instance.resetRide();
      return 'Ride cancelled · $selectedReason';
    }

    isLoading = true;
    bool errorHandled = false;
    try {
      String? resultMsg;
      await _repository.cancelRide(
        rideId: rideId,
        reason: selectedReason,
        onSuccess: (msg) {
          resultMsg = msg;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to cancel ride.';
          onError?.call(msg);
        },
      );
      if (resultMsg != null) {
        BookingSession.instance.resetRide();
      }
      return resultMsg;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to cancel ride.');
      }
      return null;
    } finally {
      isLoading = false;
    }
  }
}
