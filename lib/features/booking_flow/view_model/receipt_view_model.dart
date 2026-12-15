import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/booking_flow/model/booking_models.dart'
    show FareLineItem;

class ReceiptViewModel extends ViewModel {
  final BookingRepository _repository;

  ReceiptViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  RideReceiptModel? _receipt;

  String get totalFare => _receipt?.totalFare ?? '₹0.00';
  String get status => _receipt?.status ?? '';
  String get pickup =>
      (_receipt?.pickup.isNotEmpty ?? false)
          ? _receipt!.pickup
          : BookingSession.instance.pickupAddress;
  String get dropoff =>
      (_receipt?.dropoff.isNotEmpty ?? false)
          ? _receipt!.dropoff
          : BookingSession.instance.dropoffAddress;
  String get paymentMethod => _receipt?.paymentMethod ?? '';
  String get tripDateTime => _receipt?.tripDateTime ?? '';
  List<FareLineItem> get breakdown =>
      List.unmodifiable(_receipt?.breakdown ?? const []);

  Future<void> fetchReceipt({
    int? rideId,
    ValueChanged<String>? onError,
  }) async {
    final targetId = rideId ?? BookingSession.instance.activeRideId;
    if (targetId == null || targetId <= 0) return;

    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getReceipt(
        rideId: targetId,
        onSuccess: (model) {
          _receipt = model;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load receipt.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load receipt.');
      }
    } finally {
      isLoading = false;
    }
  }
}
