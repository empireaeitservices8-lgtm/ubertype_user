import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view/cancel_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/chat_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_complete_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/driver_arriving_view_model.dart';
import 'package:zipo_user/features/booking_flow/view/trip_in_progress_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class DriverArrivingScreen extends StatefulWidget {
  static const routeName = '/DriverArrivingScreen';

  const DriverArrivingScreen({super.key});

  @override
  State<DriverArrivingScreen> createState() => _DriverArrivingScreenState();
}

class _DriverArrivingScreenState extends State<DriverArrivingScreen>
    with SingleTickerProviderStateMixin {
  late final DriverArrivingViewModel _viewModel;
  late final AnimationController _arrivalController;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _viewModel = DriverArrivingViewModel();
    _arrivalController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startPolling();
    });
  }

  void _goToTripInProgress() {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    _viewModel.stopPolling();
    Navigator.pushReplacementNamed(
      context,
      TripInProgressScreen.routeName,
    );
  }

  void _goToTripComplete() {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    _viewModel.stopPolling();
    Navigator.pushReplacementNamed(
      context,
      TripCompleteScreen.routeName,
    );
  }

  void _startPolling() {
    _viewModel.startPolling(
      onTripStarted: _goToTripInProgress,
      onTripCompleted: _goToTripComplete,
      onStatusUpdate: (ride) {
        if (!mounted || _hasNavigated) return;
        if (ride.isCancelled) {
          _hasNavigated = true;
          _viewModel.stopPolling();
          BookingSession.instance.resetRide();
          showToast('Ride was cancelled');
          if (Navigator.canPop(context)) Navigator.pop(context);
        } else if (ride.isCompleted) {
          _goToTripComplete();
        } else if (ride.isInProgress) {
          _goToTripInProgress();
        }
      },
      onError: (msg) => showToast(msg),
    );
  }

  @override
  void dispose() {
    _arrivalController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openChat() async {
    await Navigator.pushNamed(context, ChatScreen.routeName);
  }

  Future<void> _openCancelRide() async {
    _viewModel.stopPolling();
    await Navigator.pushNamed(context, CancelRideScreen.routeName);
    if (mounted && BookingSession.instance.activeRideId != null) {
      _startPolling();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors().colorWhite,
          body: Consumer<DriverArrivingViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: _mapSection(vm),
                  ),
                  _driverSheet(context, vm),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _mapSection(DriverArrivingViewModel vm) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _DriverArrivingMapPainter(),
          ),
        ),
        // Floating top-center ETA pill
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 14.h),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, TripInProgressScreen.routeName);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 10.h,
                  ),
                decoration: BoxDecoration(
                  color: AppColors().colorWhite,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors().color14112B.withValues(alpha: 0.1),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10.r,
                        height: 10.r,
                        decoration: BoxDecoration(
                          color: AppColors().color10B981,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        vm.etaText,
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
          ),
        ),
      ],
    );
  }

  Widget _driverSheet(BuildContext context, DriverArrivingViewModel vm) {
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
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    vm.arrivalHeading,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (vm.pinCode.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors().colorECE8FF,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Text(
                        vm.pinCode,
                        style: TextStyle(
                          color: AppColors().color5B3DF5,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(3.r),
                child: Container(
                  height: 4.h,
                  width: double.infinity,
                  color: AppColors().colorECE8FF,
                  child: AnimatedBuilder(
                    animation: _arrivalController,
                    builder: (_, __) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor:
                            vm.isDriverArrived ? 1.0 : _arrivalController.value,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors().color5B3DF5,
                                AppColors().color8C6BFF,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              _driverCard(context, vm),
              SizedBox(height: 18.h),
              _routeSummary(vm),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50.h,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Trip link copied to share'),
                              backgroundColor: AppColors().color5B3DF5,
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors().colorWhite,
                          side: BorderSide(
                            color: AppColors().colorE5E3EE,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.ios_share_rounded,
                              color: AppColors().color14112B,
                              size: 18.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Share trip',
                              style: TextStyle(
                                color: AppColors().color14112B,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 50.h,
                      child: Material(
                        color: AppColors().colorFDE8E8,
                        borderRadius: BorderRadius.circular(25.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25.r),
                          onTap: _openCancelRide,
                          child: Center(
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors().colorEA4335,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _driverCard(BuildContext context, DriverArrivingViewModel vm) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: AppColors().color5B3DF5,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              vm.driverInitial,
              style: TextStyle(
                color: AppColors().colorWhite,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.driverName.isNotEmpty ? vm.driverName : 'Driver assigned',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (vm.ratingAndTrips.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: AppColors().colorF59E0B,
                        size: 15.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        vm.ratingAndTrips,
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                if (vm.vehicleInfo.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    vm.vehicleInfo,
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Call button
          Material(
            color: AppColors().color5B3DF5,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Calling ${vm.driverName}...'),
                    backgroundColor: AppColors().color5B3DF5,
                  ),
                );
              },
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Icon(
                  Icons.phone_outlined,
                  color: AppColors().colorWhite,
                  size: 19.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          // Message button
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: AppColors().colorWhite,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors().colorE5E3EE, width: 1.2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _openChat,
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors().color5B3DF5,
                  size: 18.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _routeSummary(DriverArrivingViewModel vm) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Column(
            children: [
              Container(
                width: 12.r,
                height: 12.r,
                decoration: BoxDecoration(
                  color: AppColors().colorWhite,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors().color5B3DF5, width: 3),
                ),
              ),
              CustomPaint(
                size: Size(2.w, 30.h),
                painter: _RouteDashPainter(),
              ),
              Container(
                width: 11.r,
                height: 11.r,
                decoration: BoxDecoration(
                  color: AppColors().color14112B,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PICKUP',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.pickupAddress,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'DROP-OFF',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.dropoffAddress,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RouteDashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors().colorB9A6FF
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dash = 3.0;
    const gap = 4.0;
    double y = 3.0;
    final x = size.width / 2;
    while (y < size.height - 3) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dash), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DriverArrivingMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppColors().colorEEECF8,
    );

    final parkPaint = Paint()..color = AppColors().colorD9F3E8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.74, h * 0.08, w * 0.20, h * 0.16),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.62, w * 0.24, h * 0.26),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    final waterPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.28, 0)
      ..quadraticBezierTo(w * 0.14, h * 0.18, 0, h * 0.28)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    canvas.drawLine(Offset(w * 0.30, 0), Offset(w * 0.30, h), roadPaint);
    canvas.drawLine(Offset(w * 0.68, 0), Offset(w * 0.68, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.22), Offset(w, h * 0.22), roadPaint);
    canvas.drawLine(Offset(0, h * 0.54), Offset(w, h * 0.54), roadPaint);
    canvas.drawLine(Offset(0, h * 0.86), Offset(w, h * 0.86), roadPaint);

    // Driver to pickup route curve
    final driverPos = Offset(w * 0.21, h * 0.82);
    final destPos = Offset(w * 0.78, h * 0.36);

    final path = Path()
      ..moveTo(driverPos.dx, driverPos.dy)
      ..cubicTo(w * 0.22, h * 0.64, w * 0.36, h * 0.60, w * 0.34, h * 0.46)
      ..cubicTo(w * 0.34, h * 0.40, w * 0.60, h * 0.42, destPos.dx, destPos.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors().color5B3DF5
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Purple halo + driver car marker
    canvas.drawCircle(
      driverPos,
      24,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.18),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: driverPos, width: 16, height: 28),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors().color5B3DF5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(driverPos.dx, driverPos.dy - 4),
          width: 10,
          height: 6,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors().colorWhite.withValues(alpha: 0.75),
    );

    // Destination dark rounded square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: destPos, width: 18, height: 18),
        const Radius.circular(5),
      ),
      Paint()..color = AppColors().color14112B,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
