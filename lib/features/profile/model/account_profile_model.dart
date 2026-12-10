class AccountProfileModel {
  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String? profilePhoto;
  final String rating;
  final bool isZipoOneMember;
  final String referralCode;
  final bool pushNotificationsEnabled;
  final bool promoNotificationsEnabled;
  final bool locationSharingEnabled;

  const AccountProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    this.profilePhoto,
    required this.rating,
    required this.isZipoOneMember,
    required this.referralCode,
    required this.pushNotificationsEnabled,
    required this.promoNotificationsEnabled,
    required this.locationSharingEnabled,
  });

  factory AccountProfileModel.fromJson(Map<dynamic, dynamic> json) {
    final first = json['first_name']?.toString() ?? '';
    final last = json['last_name']?.toString() ?? '';
    final full = json['full_name']?.toString() ?? '$first $last'.trim();

    return AccountProfileModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      firstName: first,
      lastName: last,
      fullName: full,
      phoneNumber: json['phone_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      profilePhoto: json['profile_photo']?.toString(),
      rating: json['rating']?.toString() ?? '5.00',
      isZipoOneMember: json['is_zipo_one_member'] == true,
      referralCode: json['referral_code']?.toString() ?? '',
      pushNotificationsEnabled: json['push_notifications_enabled'] == true,
      promoNotificationsEnabled: json['promo_notifications_enabled'] == true,
      locationSharingEnabled: json['location_sharing_enabled'] == true,
    );
  }
}
