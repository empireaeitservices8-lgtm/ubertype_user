import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/features/booking_flow/view/search_destination_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_complete_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/trip_in_progress_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class TripInProgressScreen extends StatefulWidget {
  static const routeName = '/TripInProgressScreen';

  const TripInProgressScreen({super.key});

  @override
  State<TripInProgressScreen> createState() => _TripInProgressScreenState();
}

class _TripInProgressScreenState extends State<TripInProgressScreen>
    with SingleTickerProviderStateMixin {
  late final TripInProgressViewModel _viewModel;
  late final AnimationController _tripController;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _viewModel = TripInProgressViewModel();
    _tripController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.startPolling(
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
          }
        },
        onError: (msg) => showToast(msg),
      );
    });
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

  @override
  void dispose() {
    _tripController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pushAndResume(String routeName) async {
    await Navigator.pushNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors().colorWhite,
          body: Consumer<TripInProgressViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: _mapSection(vm),
                  ),
                  _tripSheet(context, vm),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _mapSection(TripInProgressViewModel vm) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _TripProgressMapPainter(),
          ),
        ),
        // Floating dark heading banner
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: AppColors().color14112B,
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors().color14112B.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.navigation_outlined,
                    color: AppColors().colorWhite,
                    size: 22.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vm.destinationTitle,
                          style: TextStyle(
                            color: AppColors().colorWhite,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          vm.arrivalTime,
                          style: TextStyle(
                            color: AppColors().colorWhite.withValues(
                              alpha: 0.78,
                            ),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tripSheet(BuildContext context, TripInProgressViewModel vm) {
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
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    vm.remainingTime.isNotEmpty
                        ? vm.remainingTime
                        : 'Trip in progress',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (vm.remainingDistance.isNotEmpty) ...[
                    SizedBox(width: 8.w),
                    Text(
                      '· ${vm.remainingDistance}',
                      style: TextStyle(
                        color: AppColors().color767389,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 14.h),
              AnimatedBuilder(
                animation: _tripController,
                builder: (_, __) {
                  final progress = 0.25 + (_tripController.value * 0.75);
                  return _tripProgressBar(progress);
                },
              ),
              SizedBox(height: 18.h),
              // Driver compact card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors().colorF6F5F8,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: AppColors().color5B3DF5,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        vm.driverInitial,
                        style: TextStyle(
                          color: AppColors().colorWhite,
                          fontSize: 18.sp,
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
                            vm.driverHeader,
                            style: TextStyle(
                              color: AppColors().color14112B,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            vm.vehicleAndRating,
                            style: TextStyle(
                              color: AppColors().color767389,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: AppColors().colorWhite,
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
                          width: 38.r,
                          height: 38.r,
                          child: Icon(
                            Icons.phone_outlined,
                            color: AppColors().color5B3DF5,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              // Safety & Share status buttons
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: Material(
                        color: AppColors().colorECE8FF,
                        borderRadius: BorderRadius.circular(24.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24.r),
                          onTap: () =>
                              _pushAndResume(SafetyToolkitScreen.routeName),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                color: AppColors().color5B3DF5,
                                size: 18.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Safety',
                                style: TextStyle(
                                  color: AppColors().color5B3DF5,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Live trip status shared'),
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
                            borderRadius: BorderRadius.circular(24.r),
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
                              'Share status',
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
                ],
              ),
              SizedBox(height: 16.h),
              // Change destination row
              InkWell(
                borderRadius: BorderRadius.circular(14.r),
                onTap: () =>
                    _pushAndResume(SearchDestinationScreen.routeName),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: AppColors().colorECE8FF,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.location_on_outlined,
                          color: AppColors().color5B3DF5,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Change destination',
                              style: TextStyle(
                                color: AppColors().color14112B,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Add or edit stops',
                              style: TextStyle(
                                color: AppColors().color767389,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors().color767389,
                        size: 20.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tripProgressBar(double progress) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalW = constraints.maxWidth;
        final activeW = totalW * progress.clamp(0.0, 1.0);
        return SizedBox(
          height: 14.h,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: totalW,
                height: 5.h,
                decoration: BoxDecoration(
                  color: AppColors().colorECE8FF,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
              Container(
                width: activeW,
                height: 5.h,
                decoration: BoxDecoration(
                  color: AppColors().color5B3DF5,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
              Positioned(
                left: (activeW - 7.r).clamp(0.0, totalW - 14.r),
                child: Container(
                  width: 14.r,
                  height: 14.r,
                  decoration: BoxDecoration(
                    color: AppColors().color5B3DF5,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors().colorWhite,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TripProgressMapPainter extends CustomPainter {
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
        Rect.fromLTWH(w * 0.05, h * 0.08, w * 0.20, h * 0.16),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.62, w * 0.24, h * 0.26),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    final waterPath = Path()
      ..moveTo(w * 0.56, 0)
      ..quadraticBezierTo(w * 0.70, h * 0.20, w, h * 0.30)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), roadPaint);
    canvas.drawLine(Offset(w * 0.70, 0), Offset(w * 0.70, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.24), Offset(w, h * 0.24), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);
    canvas.drawLine(Offset(0, h * 0.88), Offset(w, h * 0.88), roadPaint);

    // Active trip route
    final path = Path()
      ..moveTo(w * 0.18, h * 0.90)
      ..cubicTo(w * 0.19, h * 0.72, w * 0.30, h * 0.64, w * 0.34, h * 0.52)
      ..cubicTo(w * 0.40, h * 0.40, w * 0.66, h * 0.38, w * 0.82, h * 0.24);

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors().color5B3DF5
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Car midway along route
    final carPos = Offset(w * 0.34, h * 0.54);
    canvas.drawCircle(
      carPos,
      24,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.18),
    );
    canvas.save();
    canvas.translate(carPos.dx, carPos.dy);
    canvas.rotate(0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 15, height: 26),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors().color5B3DF5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, -4), width: 9, height: 6),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors().colorWhite.withValues(alpha: 0.75),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
