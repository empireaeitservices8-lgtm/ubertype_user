import 'package:zipo_user/features/login_Screen/model/send_otp_response.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class LoginRepository {
  final WebAPIService _apiService;

  LoginRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<SendOtpResponse> sendOtp({
    required String phoneNumber,
    Function(AppError msg)? onError,
    Function(SendOtpResponse value)? onSuccess,
  }) {
    return _apiService.executeAPI<SendOtpResponse>(
      methodToCall: _apiService.dio.post(
        urlSendOtp,
        data: {
          'phone_number': phoneNumber,
        },
      ),
      converter: (data) => SendOtpResponse.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
