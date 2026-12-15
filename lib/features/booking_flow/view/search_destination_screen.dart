import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view/confirm_pickup_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/search_destination_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class SearchDestinationScreen extends StatefulWidget {
  static const routeName = '/SearchDestinationScreen';

  const SearchDestinationScreen({super.key});

  @override
  State<SearchDestinationScreen> createState() =>
      _SearchDestinationScreenState();
}

class _SearchDestinationScreenState extends State<SearchDestinationScreen> {
  late final SearchDestinationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SearchDestinationViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchCurrentLocation(onError: (msg) => showToast(msg));
      _viewModel.searchPlaces(onError: (msg) => showToast(msg));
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
            child: Consumer<SearchDestinationViewModel>(
              builder: (context, vm, _) {
                final places = vm.filteredPlaces;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 14.h),
                      _topBar(context),
                      SizedBox(height: 20.h),
                      _routeInputCard(vm),
                      SizedBox(height: 16.h),
                      if (vm.isLoading)
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: LinearProgressIndicator(
                            color: AppColors().color5B3DF5,
                            backgroundColor: AppColors().colorECE8FF,
                            minHeight: 3,
                          ),
                        ),
                      Expanded(
                        child: places.isEmpty && !vm.isLoading
                            ? Center(
                                child: Text(
                                  'No matching destinations found',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                physics: const ClampingScrollPhysics(),
                                itemCount: places.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  indent: 54.w,
                                  color: AppColors().colorE5E3EE,
                                ),
                                itemBuilder: (context, index) {
                                  return _placeTile(vm, places[index]);
                                },
                              ),
                      ),
                      SizedBox(height: 14.h),
                      _setLocationOnMapButton(context),
                      SizedBox(height: 12.h),
                      _addStopButton(vm),
                      SizedBox(height: 20.h),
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
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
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
          'Your route',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _routeInputCard(SearchDestinationViewModel vm) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors().colorE5E3EE, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left route dots + dashed connector
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12.r,
                  height: 12.r,
                  decoration: BoxDecoration(
                    color: AppColors().color5B3DF5,
                    shape: BoxShape.circle,
                  ),
                ),
                CustomPaint(
                  size: Size(2.w, (28 + vm.stopControllers.length * 42).h),
                  painter: _DashedConnectorPainter(),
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
          // Middle stacked inputs
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: vm.pickupController,
                  cursorColor: AppColors().color5B3DF5,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _borderlessDecoration(
                    vm.isFetchingLocation
                        ? 'Detecting current location...'
                        : 'Current location',
                    hintColor: AppColors().color767389,
                  ),
                ),
                for (int i = 0; i < vm.stopControllers.length; i++) ...[
                  Divider(height: 1, color: AppColors().colorE5E3EE),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: vm.stopControllers[i],
                          cursorColor: AppColors().color5B3DF5,
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _borderlessDecoration(
                            'Add stop',
                            hintColor: AppColors().color767389,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => vm.removeStop(i),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors().color767389,
                          size: 18.sp,
                        ),
                      ),
                    ],
                  ),
                ],
                Divider(height: 1, color: AppColors().colorE5E3EE),
                TextField(
                  controller: vm.destinationController,
                  autofocus: true,
                  onChanged: vm.onDestinationChanged,
                  cursorColor: AppColors().color5B3DF5,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: _borderlessDecoration(
                    'Enter destination',
                    hintColor: AppColors().color767389.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // Right swap button
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: vm.swapLocations,
              child: Padding(
                padding: EdgeInsets.all(6.r),
                child: Icon(
                  Icons.swap_vert_rounded,
                  color: AppColors().color5B3DF5,
                  size: 22.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _borderlessDecoration(
    String hint, {
    required Color hintColor,
  }) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.transparent,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      hintText: hint,
      hintStyle: TextStyle(
        color: hintColor,
        fontSize: 15.sp,
        fontWeight: FontWeight.w500,
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 10.h),
    );
  }

  Widget _placeTile(SearchDestinationViewModel vm, DestinationPlace place) {
    return InkWell(
      onTap: () {
        vm.selectPlace(place);
        Navigator.pushNamed(context, ConfirmPickupScreen.routeName);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: AppColors().colorF6F5F8,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                place.isRecent
                    ? Icons.access_time_rounded
                    : Icons.location_on_outlined,
                color: AppColors().color767389,
                size: 19.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    place.address,
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              place.distance,
              style: TextStyle(
                color: AppColors().color767389,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setLocationOnMapButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: Material(
        color: AppColors().colorECE8FF,
        borderRadius: BorderRadius.circular(26.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(26.r),
          onTap: () {
            Navigator.pushNamed(context, ConfirmPickupScreen.routeName);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Set location on map',
                style: TextStyle(
                  color: AppColors().color5B3DF5,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addStopButton(SearchDestinationViewModel vm) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: OutlinedButton(
        onPressed: vm.addStop,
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
              Icons.add_rounded,
              color: AppColors().color14112B,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'Add a stop',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedConnectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors().colorB9A6FF
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dashHeight = 3.0;
    const dashSpace = 4.0;
    double y = 3.0;
    final x = size.width / 2;

    while (y < size.height - 3) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dashHeight), paint);
      y += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
