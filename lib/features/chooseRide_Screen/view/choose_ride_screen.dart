import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/chooseRide_Screen/view_model/choose_ride_view_model.dart';
import 'package:zipo_user/features/offers_Screen/view/offers_screen.dart';
import 'package:zipo_user/features/payment_Screen/view/payment_screen.dart';
import 'package:zipo_user/features/scheduleRide_Screen/view/schedule_ride_screen.dart';
import 'package:zipo_user/utils/colors.dart';

class ChooseRideScreen extends StatefulWidget {
  static const routeName = '/ChooseRideScreen';

  const ChooseRideScreen({super.key});

  @override
  State<ChooseRideScreen> createState() => _ChooseRideScreenState();
}

class _ChooseRideScreenState extends State<ChooseRideScreen> {
  late final ChooseRideViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChooseRideViewModel();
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
          body: Consumer<ChooseRideViewModel>(
            builder: (context, vm, _) {
              return Column(
                children: [
                  Expanded(
                    flex: 4,
                    child: _routeMapArea(context),
                  ),
                  Expanded(
                    flex: 6,
                    child: _rideListSheet(context, vm),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _routeMapArea(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          bottom: -24.h,
          child: CustomPaint(
            painter: _RoutePreviewMapPainter(),
          ),
        ),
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
                  onTap: () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
                  child: Center(
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors().color14112B,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Floating ETA badge along route
        Align(
          alignment: const Alignment(-0.22, 0.34),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors().colorWhite,
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors().color14112B.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '12 min',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rideListSheet(BuildContext context, ChooseRideViewModel vm) {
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
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Column(
            children: [
              // Drag handle
              Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors().colorD7D5E4,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Choose a ride',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '5.8 km · 12 min',
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Expanded(
                child: ListView.separated(
                  physics: const ClampingScrollPhysics(),
                  itemCount: vm.rides.length,
                  separatorBuilder: (_, __) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final ride = vm.rides[index];
                    final isSelected = vm.selectedIndex == index;
                    return _rideCard(
                      ride: ride,
                      isSelected: isSelected,
                      onTap: () => vm.selectRide(index),
                    );
                  },
                ),
              ),
              SizedBox(height: 12.h),
              _paymentPromoBar(vm),
              SizedBox(height: 14.h),
              _chooseButton(context, vm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rideCard({
    required RideOption ride,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors().colorECE8FF
              : AppColors().colorWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors().color5B3DF5
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            _carSilhouette(isSelected: isSelected),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ride.name,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    ride.subtitle,
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              ride.price,
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carSilhouette({required bool isSelected}) {
    final bodyColor =
        isSelected ? AppColors().color5B3DF5 : AppColors().colorBCBCBC;
    final roofColor =
        isSelected ? AppColors().color8C6BFF : AppColors().colorD4D4D4;
    return SizedBox(
      width: 48.w,
      height: 34.h,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 4.h,
            child: Container(
              width: 26.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: roofColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
              ),
            ),
          ),
          Positioned(
            bottom: 4.h,
            child: Container(
              width: 44.w,
              height: 14.h,
              decoration: BoxDecoration(
                color: bodyColor,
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

  Widget _paymentPromoBar(ChooseRideViewModel vm) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, PaymentScreen.routeName);
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors().color5B3DF5,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  vm.selectedPayment,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, OffersScreen.routeName);
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Text(
                  'Promo',
                  style: TextStyle(
                    color: AppColors().color5B3DF5,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors().color767389,
                  size: 18.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chooseButton(BuildContext context, ChooseRideViewModel vm) {
    return SizedBox(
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
              Navigator.pushNamed(context, ScheduleRideScreen.routeName);
            },
            child: Center(
              child: Text(
                'Choose ${vm.selectedRide.name}',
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
    );
  }
}

class _RoutePreviewMapPainter extends CustomPainter {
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
        const Radius.circular(12),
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
      ..quadraticBezierTo(w * 0.70, h * 0.22, w, h * 0.34)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h), roadPaint);
    canvas.drawLine(Offset(w * 0.70, 0), Offset(w * 0.70, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.22), Offset(w, h * 0.22), roadPaint);
    canvas.drawLine(Offset(0, h * 0.58), Offset(w, h * 0.58), roadPaint);
    canvas.drawLine(Offset(0, h * 0.88), Offset(w, h * 0.88), roadPaint);

    // Route curve from pickup (bottom-left) to destination (top-right)
    final start = Offset(w * 0.18, h * 0.82);
    final end = Offset(w * 0.79, h * 0.28);

    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.24, h * 0.56, w * 0.52, h * 0.54, w * 0.50, h * 0.44)
      ..cubicTo(w * 0.48, h * 0.36, w * 0.74, h * 0.38, end.dx, end.dy);

    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors().color5B3DF5
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Pickup dot
    canvas.drawCircle(start, 9, Paint()..color = AppColors().colorWhite);
    canvas.drawCircle(start, 6.5, Paint()..color = AppColors().color5B3DF5);

    // Destination dark rounded square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: end, width: 18, height: 18),
        const Radius.circular(5),
      ),
      Paint()..color = AppColors().color14112B,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
