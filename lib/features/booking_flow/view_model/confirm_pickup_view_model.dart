import 'package:zipo_user/providers/view_model.dart';

class ConfirmPickupViewModel extends ViewModel {
  String _pickupTitle = 'Central Mall, Gate 2';
  String get pickupTitle => _pickupTitle;

  String _pickupSubtitle = '2 min walk from you';
  String get pickupSubtitle => _pickupSubtitle;

  void setPickup({required String title, String? subtitle}) {
    _pickupTitle = title;
    if (subtitle != null) _pickupSubtitle = subtitle;
    notifyListeners();
  }

  void recenterToCurrentSpot() {
    _pickupTitle = 'Central Mall, Gate 2';
    _pickupSubtitle = '2 min walk from you';
    notifyListeners();
  }
}
