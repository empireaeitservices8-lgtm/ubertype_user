import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/activity_Screen/view_model/activity_view_model.dart';
import 'package:zipo_user/features/booking_flow/view/choose_ride_screen.dart';
import 'package:zipo_user/features/tripDetails_Screen/view/trip_details_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late final ActivityViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ActivityViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchRides(onError: (msg) => showToast(msg));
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
          backgroundColor: AppColors().colorF6F5F8,
          body: SafeArea(
            child: Consumer<ActivityViewModel>(
              builder: (context, vm, _) {
                final trips = vm.currentTrips;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 30.h),
                      Text(
                        'Activity',
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _segmentedTabs(vm),
                      SizedBox(height: 18.h),
                      Expanded(
                        child: _buildBody(context, vm, trips),
                      ),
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

  Widget _segmentedTabs(ActivityViewModel vm) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _tabPill(
              label: 'Past',
              isSelected: vm.selectedTab == 0,
              onTap: () => vm.selectTab(0, onError: (msg) => showToast(msg)),
            ),
          ),
          Expanded(
            child: _tabPill(
              label: 'Upcoming',
              isSelected: vm.selectedTab == 1,
              onTap: () => vm.selectTab(1, onError: (msg) => showToast(msg)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 40.h,
        decoration: BoxDecoration(
          color: isSelected ? AppColors().color5B3DF5 : Colors.transparent,
          borderRadius: BorderRadius.circular(22.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? AppColors().colorWhite
                : AppColors().color767389,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ActivityViewModel vm,
    List<ActivityTripItem> trips,
  ) {
    if (vm.isLoading && trips.isEmpty) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColors().color5B3DF5,
        ),
      );
    }

    if (trips.isEmpty) {
      return RefreshIndicator(
        color: AppColors().color5B3DF5,
        onRefresh: () => vm.fetchRides(onError: (msg) => showToast(msg)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            Center(
              child: Text(
                vm.errorMessage ??
                    (vm.selectedTab == 0
                        ? 'No past rides yet'
                        : 'No upcoming rides'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (vm.errorMessage != null) ...[
              SizedBox(height: 12.h),
              Center(
                child: TextButton(
                  onPressed: () =>
                      vm.fetchRides(onError: (msg) => showToast(msg)),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      color: AppColors().color5B3DF5,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors().color5B3DF5,
      onRefresh: () => vm.fetchRides(onError: (msg) => showToast(msg)),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.only(bottom: 18.h),
        itemCount: trips.length,
        separatorBuilder: (_, __) => SizedBox(height: 14.h),
        itemBuilder: (context, index) {
          return _tripCard(context, trips[index]);
        },
      ),
    );
  }

  Widget _tripCard(BuildContext context, ActivityTripItem trip) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mini map thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: SizedBox(
                  width: 64.r,
                  height: 64.r,
                  child: CustomPaint(painter: _MiniMapThumbPainter()),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            trip.destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors().color14112B,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          trip.fare,
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      trip.dateTime,
                      style: TextStyle(
                        color: AppColors().color767389,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors().colorECE8FF,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        trip.rideType,
                        style: TextStyle(
                          color: AppColors().color5B3DF5,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: Divider(height: 1, color: AppColors().colorE5E3EE),
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42.h,
                  child: Material(
                    color: AppColors().colorECE8FF,
                    borderRadius: BorderRadius.circular(21.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(21.r),
                      onTap: () {
                        Navigator.pushNamed(context, ChooseRideScreen.routeName);
                      },
                      child: Center(
                        child: Text(
                          'Rebook',
                          style: TextStyle(
                            color: AppColors().color5B3DF5,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: SizedBox(
                  height: 42.h,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        TripDetailsScreen.routeName,
                        arguments: TripDetailsScreenParams(trip: trip),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors().colorWhite,
                      side: BorderSide(
                        color: AppColors().colorE5E3EE,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(21.r),
                      ),
                    ),
                    child: Text(
                      'Details',
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMapThumbPainter extends CustomPainter {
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
        Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.28, h * 0.24),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors().colorD9F3E8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.60, w * 0.30, h * 0.32),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors().colorD9F3E8,
    );

    final water = Path()
      ..moveTo(w * 0.60, 0)
      ..quadraticBezierTo(w * 0.72, h * 0.22, w, h * 0.32)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(water, Paint()..color = AppColors().colorD8E7FF);

    final road = Paint()
      ..color = AppColors().colorWhite
      ..strokeWidth = 5;
    canvas.drawLine(Offset(w * 0.35, 0), Offset(w * 0.35, h), road);
    canvas.drawLine(Offset(w * 0.72, 0), Offset(w * 0.72, h), road);
    canvas.drawLine(Offset(0, h * 0.30), Offset(w, h * 0.30), road);
    canvas.drawLine(Offset(0, h * 0.68), Offset(w, h * 0.68), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
