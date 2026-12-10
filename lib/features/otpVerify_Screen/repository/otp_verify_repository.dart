import 'package:zipo_user/features/login_Screen/model/send_otp_response.dart';
import 'package:zipo_user/features/otpVerify_Screen/model/verify_otp_response.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class OtpVerifyRepository {
  final WebAPIService _apiService;

  OtpVerifyRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<VerifyOtpResponse> verifyOtp({
    required String phoneNumber,
    required String otpCode,
    String fcmToken = '',
    Function(AppError msg)? onError,
    Function(VerifyOtpResponse value)? onSuccess,
  }) {
    return _apiService.executeAPI<VerifyOtpResponse>(
      methodToCall: _apiService.dio.post(
        urlVerifyOtp,
        data: {
          'phone_number': phoneNumber,
          'otp_code': otpCode,
          'fcm_token': fcmToken,
        },
      ),
      converter: (data) => VerifyOtpResponse.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  Future<SendOtpResponse> resendOtp({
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
