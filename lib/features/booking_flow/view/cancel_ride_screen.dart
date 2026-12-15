import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view_model/cancel_ride_view_model.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class CancelRideScreen extends StatefulWidget {
  static const routeName = '/CancelRideScreen';

  const CancelRideScreen({super.key});

  @override
  State<CancelRideScreen> createState() => _CancelRideScreenState();
}

class _CancelRideScreenState extends State<CancelRideScreen> {
  late final CancelRideViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CancelRideViewModel();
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
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Consumer<CancelRideViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 14.h),
                                _topBar(context),
                                SizedBox(height: 24.h),
                                Text(
                                  'Tell us why you want to cancel',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                ...List.generate(vm.reasons.length, (index) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: _reasonTile(
                                      label: vm.reasons[index],
                                      isSelected: vm.selectedIndex == index,
                                      onTap: () => vm.selectReason(index),
                                    ),
                                  );
                                }),
                                SizedBox(height: 8.h),
                                _cancellationFeeBanner(),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _keepRideButton(context),
                                SizedBox(height: 12.h),
                                _cancelRideButton(context, vm),
                                SizedBox(height: 24.h),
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
          'Cancel ride?',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _reasonTile({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors().colorECE8FF
              : AppColors().colorWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors().color5B3DF5
                : AppColors().colorE5E3EE,
            width: isSelected ? 1.6 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors().color5B3DF5
                    : AppColors().colorWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors().color5B3DF5
                      : AppColors().colorD7D5E4,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      color: AppColors().colorWhite,
                      size: 15.sp,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _cancellationFeeBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorFEF3D6,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors().colorF59E0B,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A ₹30 cancellation fee may apply',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Since your driver is almost there',
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _keepRideButton(BuildContext context) {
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
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
            child: Center(
              child: Text(
                'Keep my ride',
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

  Widget _cancelRideButton(BuildContext context, CancelRideViewModel vm) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: Material(
        color: AppColors().colorFDE8E8,
        borderRadius: BorderRadius.circular(27.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(27.r),
          onTap: vm.isLoading
              ? null
              : () async {
                  final msg = await vm.cancelRide(
                    onError: (e) => showToast(e),
                  );
                  if (msg != null && context.mounted) {
                    showToast(msg);
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      MainScreen.routeName,
                      (route) => false,
                    );
                  }
                },
          child: Center(
            child: vm.isLoading
                ? SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors().colorEA4335,
                      ),
                    ),
                  )
                : Text(
                    'Cancel ride',
                    style: TextStyle(
                      color: AppColors().colorEA4335,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
