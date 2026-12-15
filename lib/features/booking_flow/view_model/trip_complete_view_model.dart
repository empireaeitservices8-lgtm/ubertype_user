import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/repository/booking_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class TripCompleteViewModel extends ViewModel {
  final BookingRepository _repository;

  TripCompleteViewModel({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  int _rating = 4;
  int get rating => _rating;

  final List<String> compliments = const [
    'Great driving',
    'Clean car',
    'Friendly',
    'Safe',
  ];

  final Set<String> _selectedCompliments = {'Clean car'};
  Set<String> get selectedCompliments => Set.unmodifiable(_selectedCompliments);

  void setRating(int value) {
    _rating = value;
    notifyListeners();
  }

  void toggleCompliment(String tag) {
    if (_selectedCompliments.contains(tag)) {
      _selectedCompliments.remove(tag);
    } else {
      _selectedCompliments.add(tag);
    }
    notifyListeners();
  }

  Future<String?> submitRating({
    int? rideId,
    ValueChanged<String>? onError,
  }) async {
    if (isLoading) return null;
    final targetId = rideId ?? BookingSession.instance.activeRideId;
    if (targetId == null || targetId <= 0) {
      onError?.call('No active ride found to rate.');
      return null;
    }

    isLoading = true;
    bool errorHandled = false;
    try {
      String? msg;
      await _repository.submitRating(
        rideId: targetId,
        rating: _rating,
        feedback: _selectedCompliments.join(', '),
        onSuccess: (m) {
          msg = m;
        },
        onError: (err) {
          errorHandled = true;
          final errorMsg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to submit rating.';
          onError?.call(errorMsg);
        },
      );
      return msg;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to submit rating.');
      }
      return null;
    } finally {
      isLoading = false;
    }
  }
}
