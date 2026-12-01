import 'package:zipo_user/providers/view_model.dart';
import 'package:permission_handler/permission_handler.dart';

enum LocationRequestResult {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
}

class LocationViewModel extends ViewModel {
  bool _isRequesting = false;
  bool get isRequesting => _isRequesting;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  bool _isGranted = false;
  bool get isGranted => _isGranted;

  Future<LocationRequestResult> requestLocationPermission() async {
    if (_isRequesting) return LocationRequestResult.denied;

    _isRequesting = true;
    _statusMessage = null;
    notifyListeners();

    try {
      final serviceStatus = await Permission.locationWhenInUse.serviceStatus;
      if (serviceStatus == ServiceStatus.disabled) {
        _statusMessage = 'Please turn on your device location (GPS) first.';
        return LocationRequestResult.serviceDisabled;
      }

      final status = await Permission.locationWhenInUse.request();

      if (status.isGranted || status.isLimited) {
        _isGranted = true;
        _statusMessage = null;
        return LocationRequestResult.granted;
      }

      if (status.isPermanentlyDenied) {
        _statusMessage =
            'Location permission is permanently denied. Please enable it in Settings.';
        return LocationRequestResult.permanentlyDenied;
      }

      _statusMessage =
          'Location permission is required to find nearby drivers.';
      return LocationRequestResult.denied;
    } finally {
      _isRequesting = false;
      notifyListeners();
    }
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
