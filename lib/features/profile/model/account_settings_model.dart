class AccountSettingsModel {
  final bool pushNotificationsEnabled;
  final bool promoNotificationsEnabled;
  final bool darkModeEnabled;
  final bool locationSharingEnabled;
  final String language;

  const AccountSettingsModel({
    required this.pushNotificationsEnabled,
    required this.promoNotificationsEnabled,
    required this.darkModeEnabled,
    required this.locationSharingEnabled,
    required this.language,
  });

  factory AccountSettingsModel.fromJson(Map<dynamic, dynamic> json) {
    return AccountSettingsModel(
      pushNotificationsEnabled:
          json['push_notifications_enabled'] == true ||
          json['push_notifications'] == true,
      promoNotificationsEnabled: json['promo_notifications_enabled'] == true,
      darkModeEnabled:
          json['dark_mode_enabled'] == true || json['dark_mode'] == true,
      locationSharingEnabled:
          json['location_sharing_enabled'] == true ||
          json['share_live_location'] == true,
      language: (json['language']?.toString().trim().isNotEmpty ?? false)
          ? json['language'].toString().trim()
          : 'English',
    );
  }
}
