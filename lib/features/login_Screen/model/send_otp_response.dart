class SendOtpResponse {
  final String message;
  final String phoneNumber;
  final int resendInSeconds;
  final String? debugOtp;

  const SendOtpResponse({
    required this.message,
    required this.phoneNumber,
    required this.resendInSeconds,
    this.debugOtp,
  });

  factory SendOtpResponse.fromJson(Map<dynamic, dynamic> json) {
    return SendOtpResponse(
      message: json['message']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      resendInSeconds: (json['resend_in_seconds'] as num?)?.toInt() ?? 30,
      debugOtp: json['debug_otp']?.toString(),
    );
  }
}
