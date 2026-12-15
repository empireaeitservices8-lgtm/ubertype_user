import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/account_settings_model.dart';
import 'package:zipo_user/features/profile/repository/settings_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

class SettingsViewModel extends ViewModel {
  final SettingsRepository _repository;

  SettingsViewModel({SettingsRepository? repository})
      : _repository = repository ?? SettingsRepository();

  bool _pushNotifications = true;
  bool get pushNotifications => _pushNotifications;

  bool _darkMode = false;
  bool get darkMode => _darkMode;

  bool _shareLiveLocation = true;
  bool get shareLiveLocation => _shareLiveLocation;

  String _selectedLanguage = 'English';
  String get selectedLanguage => _selectedLanguage;

  bool _isUpdating = false;
  bool get isUpdating => _isUpdating;

  final List<String> languages = const [
    'English',
    'Malayalam',
    'Hindi',
    'Japanese',
  ];

  void _applyModel(AccountSettingsModel model) {
    _pushNotifications = model.pushNotificationsEnabled;
    _darkMode = model.darkModeEnabled;
    _shareLiveLocation = model.locationSharingEnabled;
    _selectedLanguage = model.language;
    notifyListeners();
  }

  Future<void> fetchSettings({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getSettings(
        onSuccess: _applyModel,
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load settings.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load settings.');
      }
    } finally {
      isLoading = false;
    }
  }

  Future<void> _patchSettings({
    bool? pushNotificationsEnabled,
    bool? darkModeEnabled,
    bool? locationSharingEnabled,
    String? language,
    ValueChanged<String>? onError,
    VoidCallback? onSuccess,
  }) async {
    final prevPush = _pushNotifications;
    final prevDark = _darkMode;
    final prevLoc = _shareLiveLocation;
    final prevLang = _selectedLanguage;

    if (pushNotificationsEnabled != null) {
      _pushNotifications = pushNotificationsEnabled;
    }
    if (darkModeEnabled != null) _darkMode = darkModeEnabled;
    if (locationSharingEnabled != null) {
      _shareLiveLocation = locationSharingEnabled;
    }
    if (language != null) _selectedLanguage = language;

    _isUpdating = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      await _repository.updateSettings(
        pushNotificationsEnabled: pushNotificationsEnabled,
        darkModeEnabled: darkModeEnabled,
        locationSharingEnabled: locationSharingEnabled,
        language: language,
        onSuccess: (model) {
          _applyModel(model);
          onSuccess?.call();
        },
        onError: (err) {
          errorHandled = true;
          _pushNotifications = prevPush;
          _darkMode = prevDark;
          _shareLiveLocation = prevLoc;
          _selectedLanguage = prevLang;
          notifyListeners();
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to update settings.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      _pushNotifications = prevPush;
      _darkMode = prevDark;
      _shareLiveLocation = prevLoc;
      _selectedLanguage = prevLang;
      notifyListeners();
      if (!errorHandled) {
        onError?.call('Failed to update settings.');
      }
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<void> togglePushNotifications(
    bool value, {
    ValueChanged<String>? onError,
  }) =>
      _patchSettings(pushNotificationsEnabled: value, onError: onError);

  Future<void> toggleDarkMode(
    bool value, {
    ValueChanged<String>? onError,
  }) =>
      _patchSettings(darkModeEnabled: value, onError: onError);

  Future<void> toggleShareLiveLocation(
    bool value, {
    ValueChanged<String>? onError,
  }) =>
      _patchSettings(locationSharingEnabled: value, onError: onError);

  Future<void> setLanguage(
    String language, {
    ValueChanged<String>? onError,
    VoidCallback? onSuccess,
  }) =>
      _patchSettings(
        language: language,
        onError: onError,
        onSuccess: onSuccess,
      );
}
