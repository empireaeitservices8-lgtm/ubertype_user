import 'package:zipo_user/helpers/url_helpers.dart';

String get urlBase => UrlHelpers.baseURL;

// Auth
String get urlSendOtp => '${urlBase}auth/send-otp/';
String get urlVerifyOtp => '${urlBase}auth/verify-otp/';
String get urlCompleteProfile => '${urlBase}auth/complete-profile/';

// Rides / Activity / Booking Flow
String get urlRides => '${urlBase}rides/';
String get urlRidesEstimate => '${urlBase}rides/estimate/';
String urlRideDetails(int id) => '$urlRides$id/';
String urlRideCancel(int id) => '$urlRides$id/cancel/';
String urlRideMessages(int id) => '$urlRides$id/messages/';
String urlRideTip(int id) => '$urlRides$id/tip/';
String urlRideReceipt(int id) => '$urlRides$id/receipt/';
String urlRideRate(int id) => '$urlRides$id/rate/';

// Places & Drivers
String get urlPlacesSearch => '${urlBase}places/search/';
String get urlDriversNearby => '${urlBase}drivers/nearby/';

// Wallet & Payment Methods
String get urlWallet => '${urlBase}wallet/';
String get urlPaymentMethods => '${urlBase}payment-methods/';

// Account / Profile
String get urlAccountProfile => '${urlBase}account/profile/';
String get urlAccountSettings => '${urlBase}account/settings/';
String get urlAccountReferral => '${urlBase}account/referral/';
String get urlZipoOne => '${urlBase}account/zipo-one/';
String get urlZipoOneJoin => '${urlBase}account/zipo-one/join/';
String get urlZipoOneCancel => '${urlBase}account/zipo-one/cancel/';

// Saved Places & Notifications
String get urlSavedPlaces => '${urlBase}saved-places/';
String get urlNotifications => '${urlBase}notifications/';

// Safety
String get urlSafetyContacts => '${urlBase}safety/contacts/';
String urlSafetyContactDelete(int id) => '$urlSafetyContacts$id/';
String get urlSafetyAutoShare => '${urlBase}safety/auto-share/';
String get urlSafetySos => '${urlBase}safety/sos/';

// Help
String get urlHelp => '${urlBase}help/';
String get urlHelpTickets => '${urlBase}help/tickets/';

// Offers
String get urlOffers => '${urlBase}offers/';
String get urlOffersValidate => '${urlBase}offers/validate/';

//Register
String urlRegistrationRequestOTP = "${urlBase}register/request-otp";
String urlRegistrationVerifyOTP = "${urlBase}register/verify-otp";
String urlRegistration = "${urlBase}register/store";

String urlLoginGenerateOrganization = "${urlBase}owner/mobile/login";
String urlLoginVerify = "${urlBase}owner/mobile/login/verify";
String urlGetDeviceUserCount = '${urlBase}owner/home/device-user-count';
String urlGetLicenseSummary = '${urlBase}owner/home/license-summary';
String urlGetDeviceList = '${urlBase}owner/device/list';
String urlGetDeviceGroupList = '${urlBase}owner/device-group/list';
String urlGetAddDeviceInDeviceGroup = '${urlBase}owner/device-group/add-device';
String urlGetAddDeviceGroup = '${urlBase}owner/device-group/add';
String urlGetDeviceGroupChangeName = '${urlBase}owner/device-group/change-name';
String urlGetDeviceGroupDeviceList = '${urlBase}owner/device-group/device-list';

String urlAddNewBTDevice = '${urlBase}owner/device/add';
String urlGetDeviceTypeList = '${urlBase}owner/device-type';
String urlGetRemoveDevice = '${urlBase}owner/device/remove';
String urlRemoveUserFromDeviceSharedList =
    '${urlBase}owner/device/device-key-revoke';
String urlGetUserDeleteDevice = '${urlBase}owner/user/delete-device';
String urlTransferDeviceKey = '${urlBase}owner/device/transfer-key/user';
String urlDeleteUserGroup = '${urlBase}owner/user-group/delete';
String urlAddUser = '${urlBase}owner/user/add';
String urlgetUserList = '${urlBase}owner/user/list';
String urlRemoveDeviceGroup = '${urlBase}owner/device-group/delete';
String urlAdminEnableBiometric = '${urlBase}owner/config/biometric-login/store';
