import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/activity_Screen/view_model/activity_view_model.dart';
import 'package:zipo_user/features/tripDetails_Screen/model/trip_details_model.dart';
import 'package:zipo_user/features/tripDetails_Screen/repository/trip_details_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class TripDetailsViewModel extends ViewModel {
  final TripDetailsRepository _repository;

  ActivityTripItem _trip;
  ActivityTripItem get trip => _trip;

  TripDetailsModel? _details;
  TripDetailsModel? get details => _details;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TripDetailsViewModel({
    ActivityTripItem? trip,
    TripDetailsRepository? repository,
  })  : _repository = repository ?? TripDetailsRepository(),
        _trip = trip ??
            const ActivityTripItem(
              destination: '',
              pickup: '',
              dateShort: '',
              dateTime: '',
              rideType: '',
              fare: '₹0',
              driverName: '',
              driverInitial: 'X',
              vehicleInfo: '',
              paymentAndMeta: '',
              userRating: 0,
            );

  Future<void> fetchTripDetails({
    int? id,
    ValueChanged<String>? onError,
  }) async {
    final rideId = id ?? _trip.id;
    if (rideId <= 0) return;

    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;

    try {
      await _repository.getTripDetails(
        id: rideId,
        onSuccess: (model) {
          _details = model;
          _trip = model.toActivityTripItem(existing: _trip);
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load trip details.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load trip details.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }
}
