import 'package:zipo_user/features/profile/model/account_profile_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class ProfileRepository {
  final WebAPIService _apiService;

  ProfileRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<AccountProfileModel> getProfile({
    Function(AppError msg)? onError,
    Function(AccountProfileModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<AccountProfileModel>(
      methodToCall: _apiService.dio.get(urlAccountProfile),
      converter: (data) => AccountProfileModel.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  Future<AccountProfileModel> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    Function(AppError msg)? onError,
    Function(AccountProfileModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<AccountProfileModel>(
      methodToCall: _apiService.dio.patch(
        urlAccountProfile,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
        },
      ),
      converter: (data) => AccountProfileModel.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
