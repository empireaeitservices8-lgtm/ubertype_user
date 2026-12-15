import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/booking_flow/model/booking_models.dart'
    show RideOption;

class ChooseRideViewModel extends ViewModel {
  final BookingRepository _repository;

  ChooseRideViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  int _paymentIndex = 0;
  final List<String> paymentMethods = const ['Wallet', 'Cash', 'UPI', 'Card'];
  String get selectedPayment => paymentMethods[_paymentIndex];

  List<RideOption> _rides = [];
  List<RideOption> get rides => List.unmodifiable(_rides);

  String? _promoCode = BookingSession.instance.promoCode;
  String? get promoCode => _promoCode;

  bool _isBooking = false;
  bool get isBooking => _isBooking;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _tripSummary = '';
  String get tripSummary => _tripSummary;

  String _etaLabel = '';
  String get etaLabel => _etaLabel;

  RideOption? get selectedRide =>
      _rides.isNotEmpty && _selectedIndex < _rides.length
          ? _rides[_selectedIndex]
          : null;

  void selectRide(int index) {
    if (_selectedIndex == index || index < 0 || index >= _rides.length) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void setPromoCode(String? code, {ValueChanged<String>? onError}) {
    _promoCode = (code?.trim().isNotEmpty ?? false) ? code!.trim() : null;
    BookingSession.instance.promoCode = _promoCode;
    notifyListeners();
    fetchEstimates(onError: onError);
  }

  void cyclePaymentMethod() {
    _paymentIndex = (_paymentIndex + 1) % paymentMethods.length;
    BookingSession.instance.paymentMethodType = selectedPayment.toLowerCase();
    notifyListeners();
  }

  Future<void> fetchEstimates({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;
    final session = BookingSession.instance;

    try {
      await _repository.estimateRides(
        pickupLat: session.pickupLat,
        pickupLng: session.pickupLng,
        dropoffLat: session.dropoffLat,
        dropoffLng: session.dropoffLng,
        promoCode: _promoCode,
        onSummary: (distanceKm, durationMin) {
          final parts = <String>[];
          if (distanceKm.isNotEmpty) parts.add('$distanceKm km');
          if (durationMin > 0) parts.add(_formatDuration(durationMin));
          _tripSummary = parts.join(' · ');
          _etaLabel = durationMin > 0 ? _formatDuration(durationMin) : '';
        },
        onSuccess: (options) {
          _rides = options;
          if (_selectedIndex >= _rides.length) _selectedIndex = 0;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to fetch ride estimates.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to fetch ride estimates.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h hr' : '$h hr $m min';
  }

  Future<BookedRideModel?> bookSelectedRide({
    ValueChanged<String>? onError,
  }) async {
    final ride = selectedRide;
    if (ride == null) {
      onError?.call('Please select a ride option');
      return null;
    }
    if (_isBooking) return null;

    _isBooking = true;
    notifyListeners();
    bool errorHandled = false;
    final session = BookingSession.instance;

    try {
      BookedRideModel? booked;
      await _repository.bookRide(
        vehicleCategoryId: ride.id,
        pickupAddress: session.pickupAddress,
        pickupLat: session.pickupLat,
        pickupLng: session.pickupLng,
        dropoffAddress: session.dropoffAddress,
        dropoffLat: session.dropoffLat,
        dropoffLng: session.dropoffLng,
        promoCode: _promoCode,
        paymentMethodType: selectedPayment.toLowerCase(),
        onSuccess: (model) {
          booked = model;
          session
            ..activeRideId = model.id
            ..vehicleCategoryId = ride.id
            ..rideName = ride.name
            ..estimatedFare = ride.price
            ..paymentMethodType = selectedPayment.toLowerCase();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to book ride.';
          onError?.call(msg);
        },
      );
      return booked;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to book ride.');
      }
      return null;
    } finally {
      _isBooking = false;
      notifyListeners();
    }
  }
}
