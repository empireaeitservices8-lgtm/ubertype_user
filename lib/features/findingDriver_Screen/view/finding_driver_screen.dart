import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/driverArriving_Screen/view/driver_arriving_screen.dart';
import 'package:zipo_user/features/findingDriver_Screen/view_model/finding_driver_view_model.dart';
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
  Timer? _driverFoundTimer;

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
      duration: const Duration(milliseconds: 3500),
    )..forward();

    _driverFoundTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, DriverArrivingScreen.routeName);
    });
  }

  @override
  void dispose() {
    _driverFoundTimer?.cancel();
    _radarController.dispose();
    _progressController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _cancelRequest() {
    _driverFoundTimer?.cancel();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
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
                    child: _mapRadarSection(context),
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

  Widget _mapRadarSection(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _FindingDriverMapPainter(),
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
                'Connecting you to nearby drivers',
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
              SizedBox(height: 20.h),
              // Ride summary card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: AppColors().colorF6F5F8,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    _carSilhouette(),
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

  Widget _carSilhouette() {
    return SizedBox(
      width: 48.w,
      height: 32.h,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 3.h,
            child: Container(
              width: 26.w,
              height: 11.h,
              decoration: BoxDecoration(
                color: AppColors().color8C6BFF,
                borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
              ),
            ),
          ),
          Positioned(
            bottom: 4.h,
            child: Container(
              width: 44.w,
              height: 13.h,
              decoration: BoxDecoration(
                color: AppColors().color5B3DF5,
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 8.w,
            child: Container(
              width: 9.r,
              height: 9.r,
              decoration: BoxDecoration(
                color: AppColors().color14112B,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 8.w,
            child: Container(
              width: 9.r,
              height: 9.r,
              decoration: BoxDecoration(
                color: AppColors().color14112B,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FindingDriverMapPainter extends CustomPainter {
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

    _drawCar(canvas, Offset(w * 0.24, h * 0.32), 0.48);
    _drawCar(canvas, Offset(w * 0.75, h * 0.38), -0.60);
    _drawCar(canvas, Offset(w * 0.27, h * 0.68), 0.15);
    _drawCar(canvas, Offset(w * 0.78, h * 0.65), 1.45);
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
