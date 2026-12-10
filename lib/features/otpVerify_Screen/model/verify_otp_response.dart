class VerifyOtpUser {
  final int id;
  final String phoneNumber;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? email;
  final String? profilePhoto;
  final bool isPhoneVerified;
  final bool isProfileCompleted;

  const VerifyOtpUser({
    required this.id,
    required this.phoneNumber,
    this.firstName,
    this.lastName,
    this.fullName,
    this.email,
    this.profilePhoto,
    required this.isPhoneVerified,
    required this.isProfileCompleted,
  });

  factory VerifyOtpUser.fromJson(Map<dynamic, dynamic> json) {
    return VerifyOtpUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      phoneNumber: json['phone_number']?.toString() ?? '',
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      fullName: json['full_name']?.toString(),
      email: json['email']?.toString(),
      profilePhoto: json['profile_photo']?.toString(),
      isPhoneVerified: json['is_phone_verified'] == true,
      isProfileCompleted: json['is_profile_completed'] == true,
    );
  }
}

class VerifyOtpResponse {
  final String message;
  final bool isNewUser;
  final String nextStep;
  final String? token;
  final VerifyOtpUser? user;

  const VerifyOtpResponse({
    required this.message,
    required this.isNewUser,
    required this.nextStep,
    this.token,
    this.user,
  });

  bool get needsProfileCompletion =>
      isNewUser ||
      nextStep.toLowerCase() == 'register' ||
      (user != null && !user!.isProfileCompleted);

  factory VerifyOtpResponse.fromJson(Map<dynamic, dynamic> json) {
    return VerifyOtpResponse(
      message: json['message']?.toString() ?? '',
      isNewUser: json['is_new_user'] == true,
      nextStep: json['next_step']?.toString() ?? '',
      token: json['token']?.toString(),
      user: json['user'] is Map
          ? VerifyOtpUser.fromJson(json['user'] as Map)
          : null,
    );
  }
}
