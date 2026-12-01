import 'package:zipo_user/providers/view_model.dart';

class CancelRideViewModel extends ViewModel {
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
}
