import 'package:zipo_user/features/profile_SetupScreen/model/complete_profile_response.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class ProfileSetupRepository {
  final WebAPIService _apiService;

  ProfileSetupRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<CompleteProfileResponse> completeProfile({
    required String firstName,
    required String lastName,
    required String email,
    required bool acceptedTerms,
    String fcmToken = '',
    Function(AppError msg)? onError,
    Function(CompleteProfileResponse value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<CompleteProfileResponse>(
      methodToCall: _apiService.dio.post(
        urlCompleteProfile,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'accepted_terms': acceptedTerms,
          'fcm_token': fcmToken,
        },
      ),
      converter: (data) => CompleteProfileResponse.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
