import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/account_settings_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class SettingsRepository {
  final WebAPIService _apiService;

  SettingsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<AccountSettingsModel> getSettings({
    Function(AppError msg)? onError,
    Function(AccountSettingsModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<AccountSettingsModel>(
        methodToCall: _apiService.dio.get(urlAccountSettings),
        converter: (data) => AccountSettingsModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<AccountSettingsModel> updateSettings({
    bool? pushNotificationsEnabled,
    bool? darkModeEnabled,
    bool? locationSharingEnabled,
    String? language,
    Function(AppError msg)? onError,
    Function(AccountSettingsModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final payload = <String, dynamic>{
      if (pushNotificationsEnabled != null)
        'push_notifications_enabled': pushNotificationsEnabled,
      if (darkModeEnabled != null) 'dark_mode_enabled': darkModeEnabled,
      if (locationSharingEnabled != null)
        'location_sharing_enabled': locationSharingEnabled,
      if (language != null) 'language': language,
    };
    try {
      return await _apiService.executeAPI<AccountSettingsModel>(
        methodToCall: _apiService.dio.patch(
          urlAccountSettings,
          data: payload,
        ),
        converter: (data) => AccountSettingsModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }
}
