import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view/finding_driver_screen.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/booking_flow/view/payment_screen.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/features/booking_flow/view/schedule_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/search_destination_screen.dart';
import 'package:zipo_user/features/home_Screen/view_model/home_view_model.dart';
import 'package:zipo_user/features/main_Screen/view_model/main_view_model.dart';
import 'package:zipo_user/features/notifications_Screen/view/notifications_screen.dart';
import 'package:zipo_user/features/profile/view/help_center_screen.dart';
import 'package:zipo_user/features/profile/view/saved_places_screen.dart';
import 'package:zipo_user/features/profile/view/settings_screen.dart';
import 'package:zipo_user/utils/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors().colorWhite,
          body: Consumer<HomeViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: _mapSection(context, vm),
                  ),
                  Expanded(
                    flex: 6,
                    child: _bottomPanel(context, vm),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _mapSection(BuildContext context, HomeViewModel vm) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _HomeMapPainter(),
          ),
        ),
        // Floating top bar buttons
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _floatingMapButton(
                  onTap: () => _showQuickMenu(context),
                  child: Icon(
                    Icons.menu_rounded,
                    color: AppColors().color14112B,
                    size: 22.sp,
                  ),
                ),
                _floatingMapButton(
                  onTap: () {
                    vm.markNotificationsRead();
                    Navigator.pushNamed(context, NotificationsScreen.routeName);
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors().color14112B,
                        size: 22.sp,
                      ),
                      if (vm.hasUnreadNotifications)
                        Positioned(
                          right: -1.w,
                          top: -1.h,
                          child: Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: BoxDecoration(
                              color: AppColors().colorEA4335,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors().colorWhite,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _floatingMapButton({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      width: 44.r,
      height: 44.r,
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors().color14112B.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _bottomPanel(BuildContext context, HomeViewModel vm) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: AppColors().color14112B.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors().colorD7D5E4,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            if (BookingSession.instance.activeRideId != null) ...[
              _activeRideBanner(context),
              SizedBox(height: 16.h),
            ],
            Text(
              'Where to?',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 14.h),
            _searchBar(vm),
            SizedBox(height: 14.h),
            _quickPlacesRow(vm),
            SizedBox(height: 20.h),
            Text(
              'Quick actions',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            _quickActionsRow(context, vm),
            SizedBox(height: 18.h),
            _promoBanner(context),
          ],
        ),
      ),
    );
  }

  Widget _searchBar(HomeViewModel vm) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.only(left: 16.w, right: 8.w),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: AppColors().color5B3DF5,
            size: 22.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, SearchDestinationScreen.routeName);
              },
              behavior: HitTestBehavior.opaque,
              child: Text(
                'Search destination',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          Material(
            color: AppColors().colorWhite,
            borderRadius: BorderRadius.circular(20.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(20.r),
              onTap: () {
                Navigator.pushNamed(context, ScheduleRideScreen.routeName);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: AppColors().color5B3DF5,
                      size: 16.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      vm.scheduleLabel,
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickPlacesRow(HomeViewModel vm) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(vm.quickPlaces.length, (index) {
          final place = vm.quickPlaces[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == vm.quickPlaces.length - 1 ? 0 : 10.w,
            ),
            child: Material(
              color: AppColors().colorF6F5F8,
              borderRadius: BorderRadius.circular(20.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(20.r),
                onTap: () {
                  if (place.label == 'Saved') {
                    Navigator.pushNamed(context, SavedPlacesScreen.routeName);
                  } else {
                    Navigator.pushNamed(
                      context,
                      SearchDestinationScreen.routeName,
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 9.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        place.icon,
                        color: AppColors().color5B3DF5,
                        size: 16.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        place.label,
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _activeRideBanner(BuildContext context) {
    return Material(
      color: AppColors().colorECE8FF,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: () {
          Navigator.pushNamed(context, FindingDriverScreen.routeName);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(
                Icons.local_taxi_rounded,
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'Active ride in progress · Tap to view',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionsRow(BuildContext context, HomeViewModel vm) {
    return Row(
      children: List.generate(vm.quickActions.length, (index) {
        final item = vm.quickActions[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == vm.quickActions.length - 1 ? 0 : 10.w,
            ),
            child: Material(
              color: AppColors().colorF6F5F8,
              borderRadius: BorderRadius.circular(16.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(16.r),
                onTap: () => _handleQuickAction(context, item.type),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        color: AppColors().color5B3DF5,
                        size: 24.sp,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  void _handleQuickAction(BuildContext context, HomeQuickActionType type) {
    switch (type) {
      case HomeQuickActionType.bookRide:
        Navigator.pushNamed(context, SearchDestinationScreen.routeName);
        break;
      case HomeQuickActionType.wallet:
        try {
          context.read<MainViewModel>().setTab(2);
        } catch (_) {
          Navigator.pushNamed(context, PaymentScreen.routeName);
        }
        break;
      case HomeQuickActionType.safetyToolkit:
        Navigator.pushNamed(context, SafetyToolkitScreen.routeName);
        break;
    }
  }

  void _showQuickMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors().colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors().colorD7D5E4,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 14.h),
              _menuTile(
                ctx,
                icon: Icons.favorite_border_rounded,
                title: 'Saved places',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, SavedPlacesScreen.routeName);
                },
              ),
              _menuTile(
                ctx,
                icon: Icons.local_offer_outlined,
                title: 'Offers & promos',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, OffersScreen.routeName);
                },
              ),
              _menuTile(
                ctx,
                icon: Icons.shield_outlined,
                title: 'Safety toolkit',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, SafetyToolkitScreen.routeName);
                },
              ),
              _menuTile(
                ctx,
                icon: Icons.help_outline_rounded,
                title: 'Help center',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, HelpCenterScreen.routeName);
                },
              ),
              _menuTile(
                ctx,
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, SettingsScreen.routeName);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors().color5B3DF5, size: 22.sp),
      title: Text(
        title,
        style: TextStyle(
          color: AppColors().color14112B,
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors().color767389,
        size: 20.sp,
      ),
      onTap: onTap,
    );
  }

  Widget _promoBanner(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors().color5B3DF5.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () {
            Navigator.pushNamed(context, OffersScreen.routeName);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  color: AppColors().colorWhite,
                  size: 22.sp,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Offers & Promos',
                        style: TextStyle(
                          color: AppColors().colorWhite,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Explore available offers',
                        style: TextStyle(
                          color: AppColors().colorWhite.withValues(alpha: 0.85),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors().colorWhite,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base lavender-grey map fill
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppColors().colorEEECF8,
    );

    // Park blocks (mint green)
    final parkPaint = Paint()..color = AppColors().colorD9F3E8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.12, w * 0.20, h * 0.18),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.62, w * 0.24, h * 0.28),
        const Radius.circular(16),
      ),
      parkPaint,
    );

    // Water body top-right (soft blue)
    final waterPath = Path()
      ..moveTo(w * 0.56, 0)
      ..quadraticBezierTo(w * 0.68, h * 0.20, w, h * 0.30)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    // Grid & diagonal white roads
    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    // Vertical roads
    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), roadPaint);
    canvas.drawLine(Offset(w * 0.70, 0), Offset(w * 0.70, h), roadPaint);

    // Horizontal roads
    canvas.drawLine(Offset(0, h * 0.24), Offset(w, h * 0.24), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);
    canvas.drawLine(Offset(0, h * 0.88), Offset(w, h * 0.88), roadPaint);

    // Diagonal avenue
    canvas.drawLine(
      Offset(0, h * 0.80),
      Offset(w, h * 0.34),
      roadPaint..strokeWidth = 11,
    );

    // User location puck in center
    final center = Offset(w * 0.50, h * 0.60);
    canvas.drawCircle(
      center,
      46,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      center,
      24,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.26),
    );
    canvas.drawCircle(
      center,
      13,
      Paint()..color = AppColors().colorWhite,
    );
    canvas.drawCircle(
      center,
      8.5,
      Paint()..color = AppColors().color5B3DF5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
