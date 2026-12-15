import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view/choose_ride_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/confirm_pickup_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class ConfirmPickupScreen extends StatefulWidget {
  static const routeName = '/ConfirmPickupScreen';

  const ConfirmPickupScreen({super.key});

  @override
  State<ConfirmPickupScreen> createState() => _ConfirmPickupScreenState();
}

class _ConfirmPickupScreenState extends State<ConfirmPickupScreen> {
  late final ConfirmPickupViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ConfirmPickupViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchNearbyDrivers(onError: (msg) => showToast(msg));
    });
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
          body: Consumer<ConfirmPickupViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 7,
                    child: _mapArea(context, vm),
                  ),
                  _bottomSheet(context, vm),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _mapArea(BuildContext context, ConfirmPickupViewModel vm) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _PickupMapPainter(),
          ),
        ),
        // Floating top bar
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
            child: Row(
              children: [
                _floatingSquareButton(
                  onTap: () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors().color14112B,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                    child: Container(
                      height: 44.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: AppColors().colorWhite,
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors().color14112B.withValues(
                              alpha: 0.08,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: AppColors().color5B3DF5,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              vm.pickupTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors().color14112B,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Center "Pickup here" callout + pin
        Center(
          child: Padding(
            padding: EdgeInsets.only(bottom: 36.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors().color14112B,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors().color14112B.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'Pickup here',
                    style: TextStyle(
                      color: AppColors().colorWhite,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CustomPaint(
                  size: Size(14.w, 8.h),
                  painter: _DownTrianglePainter(),
                ),
                SizedBox(height: 2.h),
                Icon(
                  Icons.location_on_rounded,
                  color: AppColors().color5B3DF5,
                  size: 42.sp,
                ),
                Container(
                  width: 10.r,
                  height: 6.r,
                  decoration: BoxDecoration(
                    color: AppColors().color14112B.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Recenter button bottom-right
        Positioned(
          right: 18.w,
          bottom: 18.h,
          child: _floatingSquareButton(
            onTap: vm.recenterToCurrentSpot,
            child: Icon(
              Icons.navigation_outlined,
              color: AppColors().color5B3DF5,
              size: 20.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _floatingSquareButton({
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

  Widget _bottomSheet(BuildContext context, ConfirmPickupViewModel vm) {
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
          padding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Confirm pickup spot',
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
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
                          vm.pickupTitle,
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          vm.pickupSubtitle,
                          style: TextStyle(
                            color: AppColors().color767389,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: AppColors().colorECE8FF,
                    borderRadius: BorderRadius.circular(18.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18.r),
                      onTap: () {
                        if (Navigator.canPop(context)) Navigator.pop(context);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 7.h,
                        ),
                        child: Text(
                          'Edit',
                          style: TextStyle(
                            color: AppColors().color5B3DF5,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                height: 54.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(27.r),
                    gradient: LinearGradient(
                      colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors().color5B3DF5.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(27.r),
                      onTap: () {
                        Navigator.pushNamed(context, ChooseRideScreen.routeName);
                      },
                      child: Center(
                        child: Text(
                          'Confirm pickup',
                          style: TextStyle(
                            color: AppColors().colorWhite,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
}

class _DownTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors().color14112B);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PickupMapPainter extends CustomPainter {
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
        Rect.fromLTWH(w * 0.72, h * 0.08, w * 0.22, h * 0.16),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.62, w * 0.22, h * 0.24),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    final waterPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.24, 0)
      ..quadraticBezierTo(w * 0.14, h * 0.14, 0, h * 0.22)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    canvas.drawLine(Offset(w * 0.30, 0), Offset(w * 0.30, h), roadPaint);
    canvas.drawLine(Offset(w * 0.68, 0), Offset(w * 0.68, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.20), Offset(w, h * 0.20), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);
    canvas.drawLine(
      Offset(0, h * 0.32),
      Offset(w, h * 0.78),
      roadPaint..strokeWidth = 9,
    );

    _drawCar(canvas, Offset(w * 0.18, h * 0.40), -0.30);
    _drawCar(canvas, Offset(w * 0.78, h * 0.58), 0.30);
    _drawCar(canvas, Offset(w * 0.82, h * 0.84), 1.10);

    // User location puck lower-left
    final userPos = Offset(w * 0.29, h * 0.72);
    canvas.drawCircle(
      userPos,
      36,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      userPos,
      19,
      Paint()..color = AppColors().color5B3DF5.withValues(alpha: 0.25),
    );
    canvas.drawCircle(userPos, 11, Paint()..color = AppColors().colorWhite);
    canvas.drawCircle(userPos, 7, Paint()..color = AppColors().color5B3DF5);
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
