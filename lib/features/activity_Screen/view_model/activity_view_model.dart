import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/activity_Screen/model/activity_trip_item.dart';
import 'package:zipo_user/features/activity_Screen/repository/activity_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/activity_Screen/model/activity_trip_item.dart';

class ActivityViewModel extends ViewModel {
  final ActivityRepository _repository;

  ActivityViewModel({ActivityRepository? repository})
      : _repository = repository ?? ActivityRepository();

  int _selectedTab = 0; // 0 = Past, 1 = Upcoming
  int get selectedTab => _selectedTab;

  List<ActivityTripItem> _pastTrips = [];
  List<ActivityTripItem> get pastTrips => List.unmodifiable(_pastTrips);

  List<ActivityTripItem> _upcomingTrips = [];
  List<ActivityTripItem> get upcomingTrips => List.unmodifiable(_upcomingTrips);

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String get currentTabKey => _selectedTab == 0 ? 'past' : 'upcoming';

  List<ActivityTripItem> get currentTrips =>
      _selectedTab == 0 ? _pastTrips : _upcomingTrips;

  void selectTab(int index, {ValueChanged<String>? onError}) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    _errorMessage = null;
    notifyListeners();
    fetchRides(tab: currentTabKey, onError: onError);
  }

  Future<void> fetchRides({
    String? tab,
    ValueChanged<String>? onError,
  }) async {
    final targetTab = tab ?? currentTabKey;
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;

    try {
      await _repository.getRides(
        tab: targetTab,
        onSuccess: (rides) {
          if (targetTab == 'past') {
            _pastTrips = rides;
          } else {
            _upcomingTrips = rides;
          }
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load rides.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load rides.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }
}
