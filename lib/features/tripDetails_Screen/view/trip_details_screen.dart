import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/activity_Screen/view_model/activity_view_model.dart';
import 'package:zipo_user/features/booking_flow/view/choose_ride_screen.dart';
import 'package:zipo_user/features/profile/view/help_center_screen.dart';
import 'package:zipo_user/features/booking_flow/view/receipt_screen.dart';
import 'package:zipo_user/features/tripDetails_Screen/view_model/trip_details_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class TripDetailsScreenParams {
  final ActivityTripItem trip;

  const TripDetailsScreenParams({required this.trip});
}

class TripDetailsScreen extends StatefulWidget {
  static const routeName = '/TripDetailsScreen';

  final TripDetailsScreenParams? params;

  const TripDetailsScreen({super.key, this.params});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  late final TripDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TripDetailsViewModel(trip: widget.params?.trip);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchTripDetails(onError: (msg) => showToast(msg));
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
          body: SafeArea(
            child: Consumer<TripDetailsViewModel>(
              builder: (context, vm, _) {
                final trip = vm.trip;
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),
                      _topBar(context),
                      if (vm.isLoading) ...[
                        SizedBox(height: 12.h),
                        LinearProgressIndicator(
                          color: AppColors().color5B3DF5,
                          backgroundColor: AppColors().colorECE8FF,
                          minHeight: 3,
                        ),
                      ],
                      SizedBox(height: 20.h),
                      _routeMapCard(trip.dateShort),
                      SizedBox(height: 22.h),
                      _routeSummary(trip),
                      SizedBox(height: 22.h),
                      _driverCard(trip),
                      SizedBox(height: 16.h),
                      _fareRow(context, trip),
                      SizedBox(height: 36.h),
                      _bottomActions(context),
                      SizedBox(height: 24.h),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: AppColors().colorF6F5F8,
            borderRadius: BorderRadius.circular(12.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(12.r),
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors().color14112B,
                  size: 24.sp,
                ),
              ),
            ),
          ),
        ),
        Text(
          'Trip details',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _routeMapCard(String dateLabel) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: SizedBox(
        width: double.infinity,
        height: 164.h,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _TripDetailsMapPainter()),
            ),
            Positioned(
              top: 12.h,
              left: 12.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors().colorWhite,
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors().color14112B.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  dateLabel,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _routeSummary(ActivityTripItem trip) {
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
                size: Size(2.w, 34.h),
                painter: _DetailsDashPainter(),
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
                trip.pickup,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 14.h),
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
                trip.destination,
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

  Widget _driverCard(ActivityTripItem trip) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(18.r),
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
              trip.driverInitial,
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
                  trip.driverName,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  trip.vehicleInfo,
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: AppColors().colorWhite,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  color: AppColors().colorF59E0B,
                  size: 16.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  'You: ${trip.userRating}',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fareRow(BuildContext context, ActivityTripItem trip) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () {
        Navigator.pushNamed(
          context,
          ReceiptScreen.routeName,
          arguments: trip.id,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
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
                Icons.receipt_long_outlined,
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
                    'Fare ${trip.fare}',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    trip.paymentAndMeta,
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
    );
  }

  Widget _bottomActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52.h,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(context, HelpCenterScreen.routeName);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors().colorWhite,
                side: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    color: AppColors().color14112B,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Get help',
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
            height: 52.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26.r),
                gradient: LinearGradient(
                  colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors().color5B3DF5.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26.r),
                  onTap: () {
                    Navigator.pushNamed(context, ChooseRideScreen.routeName);
                  },
                  child: Center(
                    child: Text(
                      'Rebook',
                      style: TextStyle(
                        color: AppColors().colorWhite,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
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
}

class _DetailsDashPainter extends CustomPainter {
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

class _TripDetailsMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppColors().colorEEECF8,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.58, w * 0.24, h * 0.30),
        const Radius.circular(12),
      ),
      Paint()..color = AppColors().colorD9F3E8,
    );

    final waterPath = Path()
      ..moveTo(w * 0.54, 0)
      ..quadraticBezierTo(w * 0.68, h * 0.24, w, h * 0.34)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = AppColors().colorD8E7FF);

    final roadPaint = Paint()
      ..color = AppColors().colorWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    canvas.drawLine(Offset(w * 0.34, 0), Offset(w * 0.34, h), roadPaint);
    canvas.drawLine(Offset(w * 0.70, 0), Offset(w * 0.70, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.24), Offset(w, h * 0.24), roadPaint);
    canvas.drawLine(Offset(0, h * 0.56), Offset(w, h * 0.56), roadPaint);
    canvas.drawLine(Offset(0, h * 0.86), Offset(w, h * 0.86), roadPaint);
    canvas.drawLine(
      Offset(0, h * 0.80),
      Offset(w, h * 0.32),
      roadPaint..strokeWidth = 8,
    );

    final routePath = Path()
      ..moveTo(w * 0.18, h * 0.80)
      ..cubicTo(w * 0.20, h * 0.60, w * 0.40, h * 0.58, w * 0.46, h * 0.44)
      ..cubicTo(w * 0.52, h * 0.30, w * 0.74, h * 0.28, w * 0.86, h * 0.22);

    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors().color5B3DF5
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
