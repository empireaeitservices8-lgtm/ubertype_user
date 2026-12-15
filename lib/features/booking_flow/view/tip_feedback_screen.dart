import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view/receipt_screen.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view_model/tip_feedback_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class TipFeedbackScreen extends StatefulWidget {
  static const routeName = '/TipFeedbackScreen';

  const TipFeedbackScreen({super.key});

  @override
  State<TipFeedbackScreen> createState() => _TipFeedbackScreenState();
}

class _TipFeedbackScreenState extends State<TipFeedbackScreen> {
  late final TipFeedbackViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TipFeedbackViewModel();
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
                        child: Consumer<TipFeedbackViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 14.h),
                                _topBar(context),
                                SizedBox(height: 26.h),
                                Center(
                                  child: Container(
                                    width: 76.r,
                                    height: 76.r,
                                    decoration: BoxDecoration(
                                      color: AppColors().color5B3DF5,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'D',
                                      style: TextStyle(
                                        color: AppColors().colorWhite,
                                        fontSize: 30.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                Center(
                                  child: Text(
                                    BookingSession.instance.driverName.isNotEmpty
    ? 'Tip ${BookingSession.instance.driverName}'
    : 'Tip your driver',
                                    style: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Center(
                                  child: Text(
                                    '100% of your tip goes to the driver',
                                    style: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                _tipOptionsRow(vm),
                                if (vm.isOtherSelected) ...[
                                  SizedBox(height: 12.h),
                                  _customTipField(vm),
                                ],
                                SizedBox(height: 24.h),
                                Text(
                                  'Leave a comment',
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                _commentField(vm),
                                SizedBox(height: 16.h),
                                _tipInfoBanner(),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _addTipButton(context, vm),
                                SizedBox(height: 14.h),
                                Center(
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        ReceiptScreen.routeName,
                                      );
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 6.h,
                                      ),
                                      child: Text(
                                        'Skip',
                                        style: TextStyle(
                                          color: AppColors().color767389,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 18.h),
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
          'Add a tip',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _tipOptionsRow(TipFeedbackViewModel vm) {
    return Row(
      children: List.generate(vm.tipOptions.length, (index) {
        final isSelected = vm.selectedTipIndex == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == vm.tipOptions.length - 1 ? 0 : 10.w,
            ),
            child: GestureDetector(
              onTap: () => vm.selectTip(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 58.h,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors().color5B3DF5
                      : AppColors().colorF6F5F8,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  vm.tipOptions[index],
                  style: TextStyle(
                    color: isSelected
                        ? AppColors().colorWhite
                        : AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _customTipField(TipFeedbackViewModel vm) {
    return TextField(
      controller: vm.customTipController,
      keyboardType: TextInputType.number,
      onChanged: vm.onCustomTipChanged,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      cursorColor: AppColors().color5B3DF5,
      style: TextStyle(
        color: AppColors().color14112B,
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors().colorWhite,
        prefixText: '₹ ',
        prefixStyle: TextStyle(
          color: AppColors().color5B3DF5,
          fontSize: 15.sp,
          fontWeight: FontWeight.w700,
        ),
        hintText: 'Enter tip amount',
        hintStyle: TextStyle(
          color: AppColors().color767389.withValues(alpha: 0.7),
          fontSize: 14.sp,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors().color5B3DF5, width: 1.6),
        ),
      ),
    );
  }

  Widget _commentField(TipFeedbackViewModel vm) {
    return TextField(
      controller: vm.commentController,
      maxLines: 4,
      cursorColor: AppColors().color5B3DF5,
      style: TextStyle(
        color: AppColors().color14112B,
        fontSize: 14.sp,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors().colorWhite,
        hintText: 'Thanks for the smooth ride...',
        hintStyle: TextStyle(
          color: AppColors().color767389.withValues(alpha: 0.7),
          fontSize: 13.sp,
        ),
        contentPadding: EdgeInsets.all(14.r),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(color: AppColors().color5B3DF5, width: 1.6),
        ),
      ),
    );
  }

  Widget _tipInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorECE8FF,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.favorite_border_rounded,
            color: AppColors().color5B3DF5,
            size: 18.sp,
          ),
          SizedBox(width: 10.w),
          Text(
            'Tips help drivers earn more',
            style: TextStyle(
              color: AppColors().color767389,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _addTipButton(BuildContext context, TipFeedbackViewModel vm) {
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
                    FocusScope.of(context).unfocus();
                    final msg = await vm.submitTip(
                      onError: (e) => showToast(e),
                    );
                    if (msg != null && context.mounted) {
                      showToast(msg);
                      Navigator.pushNamed(context, ReceiptScreen.routeName);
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
                      vm.ctaLabel,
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
