import 'package:zipo_user/features/otpVerify_Screen/model/verify_otp_response.dart';

class CompleteProfileResponse {
  final String message;
  final String? token;
  final VerifyOtpUser? user;

  const CompleteProfileResponse({
    required this.message,
    this.token,
    this.user,
  });

  factory CompleteProfileResponse.fromJson(Map<dynamic, dynamic> json) {
    return CompleteProfileResponse(
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString(),
      user: json['user'] is Map
          ? VerifyOtpUser.fromJson(json['user'] as Map)
          : null,
    );
  }
}
