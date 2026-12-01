import 'package:zipo_user/providers/view_model.dart';

class SettingsViewModel extends ViewModel {
  bool _pushNotifications = true;
  bool get pushNotifications => _pushNotifications;

  bool _darkMode = false;
  bool get darkMode => _darkMode;

  bool _shareLiveLocation = true;
  bool get shareLiveLocation => _shareLiveLocation;

  String _selectedLanguage = 'English';
  String get selectedLanguage => _selectedLanguage;

  final List<String> languages = const ['English', 'Hindi', 'Japanese'];

  void togglePushNotifications(bool value) {
    _pushNotifications = value;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
  }

  void toggleShareLiveLocation(bool value) {
    _shareLiveLocation = value;
    notifyListeners();
  }

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }
}
