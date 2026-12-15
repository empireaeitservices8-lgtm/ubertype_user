import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view/cancel_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view/driver_arriving_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_complete_screen.dart';
import 'package:zipo_user/features/booking_flow/view/trip_in_progress_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/finding_driver_view_model.dart';
import 'package:zipo_user/features/booking_flow/widgets/ride_vehicle_icon.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class FindingDriverScreen extends StatefulWidget {
  static const routeName = '/FindingDriverScreen';

  const FindingDriverScreen({super.key});

  @override
  State<FindingDriverScreen> createState() => _FindingDriverScreenState();
}

class _FindingDriverScreenState extends State<FindingDriverScreen>
    with TickerProviderStateMixin {
  late final FindingDriverViewModel _viewModel;
  late final AnimationController _radarController;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _viewModel = FindingDriverViewModel();

    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startPolling();
    });
  }

  void _startPolling() {
    _viewModel.startPolling(
      onDriverAssigned: (ride) {
        if (!mounted) return;
        if (ride.isCompleted) {
          Navigator.pushReplacementNamed(
            context,
            TripCompleteScreen.routeName,
          );
        } else if (ride.isInProgress) {
          Navigator.pushReplacementNamed(
            context,
            TripInProgressScreen.routeName,
          );
        } else {
          Navigator.pushReplacementNamed(
            context,
            DriverArrivingScreen.routeName,
          );
        }
      },
      onCancelled: () {
        if (!mounted) return;
        showToast('Ride was cancelled');
        if (Navigator.canPop(context)) Navigator.pop(context);
      },
    );
  }

  @override
  void dispose() {
    _radarController.dispose();
    _progressController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _cancelRequest() async {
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
          body: Consumer<FindingDriverViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 6,
                    child: _mapRadarSection(context, vm),
                  ),
                  _bottomSheet(vm),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _mapRadarSection(BuildContext context, FindingDriverViewModel vm) {
    final session = BookingSession.instance;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _FindingDriverMapPainter(
              nearbyDrivers: vm.nearbyDrivers,
              pickupLat: double.tryParse(session.pickupLat),
              pickupLng: double.tryParse(session.pickupLng),
            ),
          ),
        ),
        // Animated radar rings in center
        Center(
          child: AnimatedBuilder(
            animation: _radarController,
            builder: (_, __) {
              final pulse = 0.94 + (_radarController.value * 0.10);
              return Transform.scale(
                scale: pulse,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 268.r,
                      height: 268.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors().color5B3DF5.withValues(alpha: 0.07),
                      ),
                    ),
                    Container(
                      width: 192.r,
                      height: 192.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors().color5B3DF5.withValues(alpha: 0.12),
                      ),
                    ),
                    Container(
                      width: 120.r,
                      height: 120.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors().color5B3DF5.withValues(alpha: 0.20),
                      ),
                    ),
                    Container(
                      width: 68.r,
                      height: 68.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors().color5B3DF5.withValues(alpha: 0.30),
                      ),
                    ),
                    Container(
                      width: 24.r,
                      height: 24.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors().colorWhite,
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 15.r,
                        height: 15.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors().color5B3DF5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Floating top-left close button
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
            child: Container(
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
                  onTap: _cancelRequest,
                  child: Center(
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors().color14112B,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bottomSheet(FindingDriverViewModel vm) {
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
          padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 22.h),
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
              SizedBox(height: 20.h),
              Text(
                'Finding your driver...',
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                vm.statusLabel,
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(height: 18.h),
              // Animated progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: Container(
                  height: 5.h,
                  width: double.infinity,
                  color: AppColors().colorECE8FF,
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (_, __) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.15 + (_progressController.value * 0.85),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors().color5B3DF5,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              if (vm.nearbyDrivers.isNotEmpty) ...[
                _nearbyDriversList(vm),
                SizedBox(height: 14.h),
              ],
              // Ride summary card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: AppColors().colorF6F5F8,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    RideVehicleIcon(
                      categoryName: vm.rideName,
                      width: 54.w,
                      height: 42.h,
                      isSelected: true,
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vm.rideName,
                            style: TextStyle(
                              color: AppColors().color14112B,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            vm.paymentAndPickup,
                            style: TextStyle(
                              color: AppColors().color767389,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      vm.fare,
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: OutlinedButton(
                  onPressed: _cancelRequest,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors().colorWhite,
                    side: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.r),
                    ),
                  ),
                  child: Text(
                    'Cancel request',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nearbyDriversList(FindingDriverViewModel vm) {
    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vm.nearbyDrivers.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final driver = vm.nearbyDrivers[index];
          final subtitle = [
            if (driver.vehicle.isNotEmpty) driver.vehicle,
            '${driver.etaMinutes} min',
          ].join(' · ');

          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors().colorECE8FF.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 14.r,
                  backgroundColor: AppColors().color5B3DF5,
                  child: Text(
                    driver.name.isNotEmpty ? driver.name[0].toUpperCase() : 'D',
                    style: TextStyle(
                      color: AppColors().colorWhite,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      driver.name,
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors().color767389,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FindingDriverMapPainter extends CustomPainter {
  final List<NearbyDriverModel> nearbyDrivers;
  final double? pickupLat;
  final double? pickupLng;

  const _FindingDriverMapPainter({
    this.nearbyDrivers = const [],
    this.pickupLat,
    this.pickupLng,
  });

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
        Rect.fromLTWH(w * 0.72, h * 0.62, w * 0.24, h * 0.28),
        const Radius.circular(16),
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
      ..strokeWidth = 10;

    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), roadPaint);
    canvas.drawLine(Offset(w * 0.70, 0), Offset(w * 0.70, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.22), Offset(w, h * 0.22), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);
    canvas.drawLine(Offset(0, h * 0.88), Offset(w, h * 0.88), roadPaint);
    canvas.drawLine(
      Offset(0, h * 0.80),
      Offset(w, h * 0.34),
      roadPaint..strokeWidth = 10,
    );

    for (int i = 0; i < nearbyDrivers.length; i++) {
      final driver = nearbyDrivers[i];
      final pos = _positionForDriver(driver, i, nearbyDrivers.length, w, h);
      final angle = math.atan2(pos.dy - h * 0.5, pos.dx - w * 0.5) + math.pi / 2;
      _drawCar(canvas, pos, angle);
    }
  }

  Offset _positionForDriver(
    NearbyDriverModel driver,
    int index,
    int total,
    double w,
    double h,
  ) {
    final dLat = driver.latValue;
    final dLng = driver.lngValue;
    if (dLat != null &&
        dLng != null &&
        pickupLat != null &&
        pickupLng != null &&
        ((dLat - pickupLat!).abs() > 0.00001 ||
            (dLng - pickupLng!).abs() > 0.00001)) {
      // Map ~0.02 degrees (~2 km) across half the radar area.
      final dxNorm = ((dLng - pickupLng!) / 0.02).clamp(-0.36, 0.36);
      final dyNorm = (-(dLat - pickupLat!) / 0.02).clamp(-0.32, 0.32);
      return Offset(w * (0.5 + dxNorm), h * (0.5 + dyNorm));
    }

    final angle = (2 * math.pi * index / math.max(total, 1)) - math.pi / 4;
    final radius = math.min(w, h) * 0.28;
    return Offset(
      w * 0.5 + math.cos(angle) * radius,
      h * 0.5 + math.sin(angle) * radius,
    );
  }

  void _drawCar(Canvas canvas, Offset pos, double angle) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 28),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors().color14112B,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, -4), width: 10, height: 6),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors().colorB9A6FF.withValues(alpha: 0.75),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FindingDriverMapPainter oldDelegate) {
    return oldDelegate.nearbyDrivers != nearbyDrivers ||
        oldDelegate.pickupLat != pickupLat ||
        oldDelegate.pickupLng != pickupLng;
  }
}
