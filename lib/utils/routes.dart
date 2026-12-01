import 'package:zipo_user/features/addCard_Screen/view/add_card_screen.dart';
import 'package:zipo_user/features/booking_flow/view/cancel_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/chat_screen.dart';
import 'package:zipo_user/features/booking_flow/view/choose_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/confirm_pickup_screen.dart';
import 'package:zipo_user/features/booking_flow/view/driver_arriving_screen.dart';
import 'package:zipo_user/features/profile/view/edit_profile_screen.dart';
import 'package:zipo_user/features/booking_flow/view/finding_driver_screen.dart';
import 'package:zipo_user/features/profile/view/help_center_screen.dart';
import 'package:zipo_user/features/profile/view/invite_friends_screen.dart';
import 'package:zipo_user/features/location_Screen/view/location_screen.dart';
import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/features/notifications_Screen/view/notifications_screen.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/onboarding_Screen/view/onboarding_screen.dart';
import 'package:zipo_user/features/otpVerify_Screen/view/otp_verify_screen.dart';
import 'package:zipo_user/features/booking_flow/view/payment_screen.dart';
import 'package:zipo_user/features/profile_SetupScreen/view/profile_setup_screen.dart';
import 'package:zipo_user/features/booking_flow/view/receipt_screen.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/features/profile/view/saved_places_screen.dart';
import 'package:zipo_user/features/booking_flow/view/schedule_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/search_destination_screen.dart';
import 'package:zipo_user/features/profile/view/settings_screen.dart';
import 'package:zipo_user/features/splashscreen/view/splashscreen.dart';
import 'package:zipo_user/features/profile/view/support_chat_screen.dart';
import 'package:zipo_user/features/booking_flow/view/tip_feedback_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_complete_screen.dart';
import 'package:zipo_user/features/tripDetails_Screen/view/trip_details_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_in_progress_screen.dart';
import 'package:zipo_user/features/profile/view/trusted_contacts_screen.dart';
import 'package:zipo_user/features/profile/view/zipo_one_screen.dart';
import 'package:zipo_user/utils/connection_failed_screen.dart';
import 'package:flutter/material.dart';

Map<String, Widget Function(BuildContext context)> appRoutes() => {
      SplashScreen.routeName: (context) => const SplashScreen(),
      OnboardingScreen.routeName: (context) => const OnboardingScreen(),
      LoginScreen.routeName: (context) => const LoginScreen(),
      ProfileSetupScreen.routeName: (context) => const ProfileSetupScreen(),
      LocationScreen.routeName: (context) => const LocationScreen(),
      MainScreen.routeName: (context) => const MainScreen(),
      SearchDestinationScreen.routeName: (context) =>
          const SearchDestinationScreen(),
      ConfirmPickupScreen.routeName: (context) => const ConfirmPickupScreen(),
      ChooseRideScreen.routeName: (context) => const ChooseRideScreen(),
      ScheduleRideScreen.routeName: (context) => const ScheduleRideScreen(),
      PaymentScreen.routeName: (context) => const PaymentScreen(),
      OffersScreen.routeName: (context) => const OffersScreen(),
      FindingDriverScreen.routeName: (context) => const FindingDriverScreen(),
      DriverArrivingScreen.routeName: (context) => const DriverArrivingScreen(),
      ChatScreen.routeName: (context) => const ChatScreen(),
      TripInProgressScreen.routeName: (context) => const TripInProgressScreen(),
      SafetyToolkitScreen.routeName: (context) => const SafetyToolkitScreen(),
      CancelRideScreen.routeName: (context) => const CancelRideScreen(),
      TripCompleteScreen.routeName: (context) => const TripCompleteScreen(),
      TipFeedbackScreen.routeName: (context) => const TipFeedbackScreen(),
      ReceiptScreen.routeName: (context) => const ReceiptScreen(),
      AddCardScreen.routeName: (context) => const AddCardScreen(),
      EditProfileScreen.routeName: (context) => const EditProfileScreen(),
      SavedPlacesScreen.routeName: (context) => const SavedPlacesScreen(),
      SettingsScreen.routeName: (context) => const SettingsScreen(),
      HelpCenterScreen.routeName: (context) => const HelpCenterScreen(),
      SupportChatScreen.routeName: (context) => const SupportChatScreen(),
      InviteFriendsScreen.routeName: (context) => const InviteFriendsScreen(),
      TrustedContactsScreen.routeName: (context) =>
          const TrustedContactsScreen(),
      ZipoOneScreen.routeName: (context) => const ZipoOneScreen(),
      NotificationsScreen.routeName: (context) => const NotificationsScreen(),
    };

Widget? _getScreen(RouteSettings settings) {
  switch (settings.name) {
    case ConnectionFailedScreen.routeName:
      ConnectionFailedScreenParams params =
          settings.arguments as ConnectionFailedScreenParams;
      return ConnectionFailedScreen(
        param: params,
      );
    case OtpVerifyScreen.routeName:
      final params = settings.arguments as OtpVerifyScreenParams?;
      return OtpVerifyScreen(params: params);
    case TripDetailsScreen.routeName:
      final params = settings.arguments as TripDetailsScreenParams?;
      return TripDetailsScreen(params: params);
    // case OwnerManageUserScreen.route:
    //   OwnerManageUserScreenParams params =
    //       settings.arguments as OwnerManageUserScreenParams;
    //   return OwnerManageUserScreen(
    //     params: params,
    //   );

    default:
      return null;
  }
}

RouteFactory onAppGenerateRoute() => (settings) {
      Widget? screen = _getScreen(settings);
      if (screen != null) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, a, __, c) {
            return FadeTransition(opacity: a, child: c);
          },
        );
      }
      return null;
    };
