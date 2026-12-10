import 'package:zipo_user/features/location_Screen/view_model/location_view_model.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/utils/colors.dart';

class LocationScreen extends StatefulWidget {
  static const routeName = '/LocationScreen';

  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  late final LocationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LocationViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _onAllowPressed(LocationViewModel vm) async {
    final result = await vm.requestLocationPermission();
    if (!mounted) return;

    if (result == LocationRequestResult.granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Location access enabled'),
          backgroundColor: AppColors().color10B981,
        ),
      );
      Navigator.pushNamed(context, MainScreen.routeName);
    } else if (result == LocationRequestResult.permanentlyDenied) {
      _showOpenSettingsDialog(vm);
    }
  }

  void _showOpenSettingsDialog(LocationViewModel vm) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors().colorWhite,
        title: Text(
          'Location Permission Required',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Location access was permanently denied. Open app settings to allow XLIV GO to access your location.',
          style: TextStyle(
            color: AppColors().color767389,
            fontSize: 14.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors().color767389),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              vm.openSettings();
            },
            child: Text(
              'Open Settings',
              style: TextStyle(
                color: AppColors().color5B3DF5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Consumer<LocationViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              children: [
                                const Spacer(flex: 2),
                                _radarIllustration(),
                                SizedBox(height: 36.h),
                                Text(
                                  'Turn on location',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                  ),
                                  child: Text(
                                    'XLIV GO uses your location to find nearby drivers, set your pickup point and keep you safe.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 14.sp,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32.h),
                                _saferRidesRow(),
                                if (vm.statusMessage != null) ...[
                                  SizedBox(height: 14.h),
                                  Text(
                                    vm.statusMessage!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors().colorDE202B,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ],
                                const Spacer(flex: 3),
                                SizedBox(height: 24.h),
                                _allowButton(vm),
                                SizedBox(height: 14.h),
                                _notNowButton(),
                                SizedBox(height: 28.h),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _radarIllustration() {
    return SizedBox(
      width: 280.r,
      height: 280.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280.r,
            height: 280.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors().colorF6F5F8,
            ),
          ),
          Container(
            width: 206.r,
            height: 206.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors().colorECE8FF,
            ),
          ),
          Container(
            width: 136.r,
            height: 136.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors().colorDDD5FF,
            ),
          ),
          Container(
            width: 78.r,
            height: 78.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors().color5B3DF5.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.location_on_outlined,
              color: AppColors().colorWhite,
              size: 36.sp,
            ),
          ),
          // Nearby driver green dots
          Positioned(
            top: 46.r,
            left: 34.r,
            child: _driverDot(),
          ),
          Positioned(
            top: 76.r,
            right: 26.r,
            child: _driverDot(),
          ),
          Positioned(
            bottom: 44.r,
            left: 44.r,
            child: _driverDot(),
          ),
          Positioned(
            bottom: 66.r,
            right: 36.r,
            child: _driverDot(),
          ),
        ],
      ),
    );
  }

  Widget _driverDot() {
    return Container(
      width: 14.r,
      height: 14.r,
      decoration: BoxDecoration(
        color: AppColors().color10B981,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _saferRidesRow() {
    return Row(
      children: [
        Container(
          width: 42.r,
          height: 42.r,
          decoration: BoxDecoration(
            color: AppColors().colorE0F7EE,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.verified_user_outlined,
            color: AppColors().color10B981,
            size: 20.sp,
          ),
        ),
        SizedBox(width: 14.w),
        Text(
          'Safer rides',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _allowButton(LocationViewModel vm) {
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
            onTap: vm.isRequesting ? null : () => _onAllowPressed(vm),
            child: Center(
              child: vm.isRequesting
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors().colorWhite,
                      ),
                    )
                  : Text(
                      'Allow while using the app',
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

  Widget _notNowButton() {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: OutlinedButton(
        onPressed: () {
          Navigator.pushNamed(context, MainScreen.routeName);
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors().colorWhite,
          side: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27.r),
          ),
        ),
        child: Text(
          'Not now',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
