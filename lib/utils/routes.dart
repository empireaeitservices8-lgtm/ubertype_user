import 'package:zipo_user/features/chooseRide_Screen/view/choose_ride_screen.dart';
import 'package:zipo_user/features/confirmPickup_Screen/view/confirm_pickup_screen.dart';
import 'package:zipo_user/features/driverArriving_Screen/view/driver_arriving_screen.dart';
import 'package:zipo_user/features/findingDriver_Screen/view/finding_driver_screen.dart';
import 'package:zipo_user/features/location_Screen/view/location_screen.dart';
import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/features/offers_Screen/view/offers_screen.dart';
import 'package:zipo_user/features/onboarding_Screen/view/onboarding_screen.dart';
import 'package:zipo_user/features/otpVerify_Screen/view/otp_verify_screen.dart';
import 'package:zipo_user/features/payment_Screen/view/payment_screen.dart';
import 'package:zipo_user/features/profile_SetupScreen/view/profile_setup_screen.dart';
import 'package:zipo_user/features/scheduleRide_Screen/view/schedule_ride_screen.dart';
import 'package:zipo_user/features/searchDestination_Screen/view/search_destination_screen.dart';
import 'package:zipo_user/features/splashscreen/view/splashscreen.dart';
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
