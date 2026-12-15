import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view/tip_feedback_screen.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view_model/trip_complete_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class TripCompleteScreen extends StatefulWidget {
  static const routeName = '/TripCompleteScreen';

  const TripCompleteScreen({super.key});

  @override
  State<TripCompleteScreen> createState() => _TripCompleteScreenState();
}

class _TripCompleteScreenState extends State<TripCompleteScreen> {
  late final TripCompleteViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TripCompleteViewModel();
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
                        padding: EdgeInsets.symmetric(horizontal: 22.w),
                        child: Consumer<TripCompleteViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              children: [
                                SizedBox(height: 36.h),
                                // Emerald arrival badge
                                Container(
                                  width: 92.r,
                                  height: 92.r,
                                  decoration: BoxDecoration(
                                    color: AppColors().colorE0F7EE,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 64.r,
                                    height: 64.r,
                                    decoration: BoxDecoration(
                                      color: AppColors().color10B981,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: AppColors().colorWhite,
                                      size: 34.sp,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 22.h),
                                Text(
                                  "You've arrived!",
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  [
  BookingSession.instance.pickupAddress,
  BookingSession.instance.dropoffAddress,
].where((e) => e.trim().isNotEmpty).join(' to '),
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 13.sp,
                                  ),
                                ),
                                SizedBox(height: 18.h),
                                Text(
                                  BookingSession.instance.estimatedFare,
                                  style: TextStyle(
                                    color: AppColors().color5B3DF5,
                                    fontSize: 34.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  BookingSession.instance.paymentMethodLabel.isNotEmpty
    ? 'Paid with ${BookingSession.instance.paymentMethodLabel}'
    : 'Payment completed',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 12.sp,
                                  ),
                                ),
                                SizedBox(height: 26.h),
                                _ratingCard(vm),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _submitButton(context, vm),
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

  Widget _ratingCard(TripCompleteViewModel vm) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: AppColors().color5B3DF5,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'D',
              style: TextStyle(
                color: AppColors().colorWhite,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            BookingSession.instance.driverName.isNotEmpty
    ? 'How was your ride with ${BookingSession.instance.driverName}?'
    : 'How was your ride?',
            style: TextStyle(
              color: AppColors().color14112B,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starNum = index + 1;
              final filled = starNum <= vm.rating;
              return GestureDetector(
                onTap: () => vm.setRating(starNum),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Icon(
                    Icons.star_rounded,
                    color: filled
                        ? AppColors().colorF59E0B
                        : AppColors().colorD7D5E4,
                    size: 34.sp,
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 18.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: vm.compliments.map((tag) {
                final isSelected = vm.selectedCompliments.contains(tag);
                return GestureDetector(
                  onTap: () => vm.toggleCompliment(tag),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors().color5B3DF5
                          : AppColors().colorWhite,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors().colorWhite
                            : AppColors().color14112B,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(BuildContext context, TripCompleteViewModel vm) {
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
            onTap: vm.isLoading
                ? null
                : () async {
                    final msg = await vm.submitRating(
                      onError: (e) => showToast(e),
                    );
                    if (msg != null && context.mounted) {
                      showToast(msg);
                      Navigator.pushNamed(context, TipFeedbackScreen.routeName);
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
                          AppColors().colorWhite,
                        ),
                      ),
                    )
                  : Text(
                      'Submit rating',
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
