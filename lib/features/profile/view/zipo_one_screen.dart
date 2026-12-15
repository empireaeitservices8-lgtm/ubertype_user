import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/view_model/zipo_one_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class ZipoOneScreen extends StatefulWidget {
  static const routeName = '/ZipoOneScreen';

  const ZipoOneScreen({super.key});

  @override
  State<ZipoOneScreen> createState() => _ZipoOneScreenState();
}

class _ZipoOneScreenState extends State<ZipoOneScreen> {
  late final ZipoOneViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ZipoOneViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchMembership(onError: (msg) => showToast(msg));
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
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors().color1B1544,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors().color1B1544, AppColors().color2A1E6E],
              ),
            ),
            child: Stack(
              children: [
                // Top-right decorative purple circle
                Positioned(
                  top: -40.h,
                  right: -120.w,
                  child: Container(
                    width: 310.r,
                    height: 310.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors().color35248F.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                SafeArea(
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
                              child: Consumer<ZipoOneViewModel>(
                                builder: (context, vm, _) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 24.h),
                                      _backButton(context),
                                      if (vm.isLoading) ...[
                                        SizedBox(height: 12.h),
                                        LinearProgressIndicator(
                                          color: AppColors().colorF59E0B,
                                          backgroundColor: AppColors()
                                              .colorWhite
                                              .withValues(alpha: 0.15),
                                          minHeight: 3,
                                        ),
                                      ],
                                      SizedBox(height: 18.h),
                                      Center(
                                        child: Container(
                                          width: 82.r,
                                          height: 82.r,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                AppColors().color8C6BFF,
                                                AppColors().color5B3DF5,
                                              ],
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.workspace_premium_rounded,
                                            color: AppColors().colorF59E0B,
                                            size: 42.sp,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 20.h),
                                      Center(
                                        child: Text(
                                          'XLIV GO One',
                                          style: TextStyle(
                                            color: AppColors().colorWhite,
                                            fontSize: 30.sp,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      Center(
                                        child: Text(
                                          'Save more on every ride and delivery',
                                          style: TextStyle(
                                            color: AppColors()
                                                .colorWhite
                                                .withValues(alpha: 0.78),
                                            fontSize: 13.sp,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 28.h),
                                      ...vm.benefits.map(
                                        (benefit) => Padding(
                                          padding: EdgeInsets.only(
                                            bottom: 14.h,
                                          ),
                                          child: _benefitRow(benefit),
                                        ),
                                      ),
                                      SizedBox(height: 18.h),
                                      _plansRow(vm),
                                      const Spacer(),
                                      SizedBox(height: 28.h),
                                      _joinButton(context, vm),
                                      if (vm.isMember) ...[
                                        SizedBox(height: 12.h),
                                        Center(
                                          child: TextButton(
                                            onPressed: vm.isSubmitting
                                                ? null
                                                : () async {
                                                    final msg =
                                                        await vm.cancelPlan(
                                                      onError: (e) =>
                                                          showToast(e),
                                                    );
                                                    if (msg != null &&
                                                        context.mounted) {
                                                      showToast(msg);
                                                    }
                                                  },
                                            child: Text(
                                              'Cancel membership',
                                              style: TextStyle(
                                                color: AppColors().colorEA4335,
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                      SizedBox(height: 14.h),
                                      Center(
                                        child: Text(
                                          'Cancel anytime · Free 7-day trial',
                                          style: TextStyle(
                                            color: AppColors()
                                                .colorWhite
                                                .withValues(alpha: 0.65),
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return Material(
      color: AppColors().colorWhite.withValues(alpha: 0.12),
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
            color: AppColors().colorWhite,
            size: 24.sp,
          ),
        ),
      ),
    );
  }

  Widget _benefitRow(String text) {
    return Row(
      children: [
        Container(
          width: 24.r,
          height: 24.r,
          decoration: BoxDecoration(
            color: AppColors().color10B981,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.check_rounded,
            color: AppColors().colorWhite,
            size: 15.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors().colorWhite,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _plansRow(ZipoOneViewModel vm) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _planCard(
            title: 'Monthly',
            price: vm.monthlyPrice,
            subtitle: 'per month',
            subtitleColor: AppColors().color767389,
            isSelected: vm.selectedPlanIndex == 0,
            onTap: () => vm.selectPlan(0),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _planCard(
                title: 'Yearly',
                price: vm.yearlyPrice,
                subtitle: 'save 44%',
                subtitleColor: AppColors().color10B981,
                isSelected: vm.selectedPlanIndex == 1,
                onTap: () => vm.selectPlan(1),
              ),
              Positioned(
                top: -12.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors().colorF59E0B,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Best value',
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _planCard({
    required String title,
    required String price,
    required String subtitle,
    required Color subtitleColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: AppColors().colorWhite,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? AppColors().color5B3DF5
                : Colors.transparent,
            width: 2.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              price,
              style: TextStyle(
                color: isSelected
                    ? AppColors().color5B3DF5
                    : AppColors().color14112B,
                fontSize: 26.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: TextStyle(
                color: subtitleColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _joinButton(BuildContext context, ZipoOneViewModel vm) {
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
              color: AppColors().color5B3DF5.withValues(alpha: 0.4),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(27.r),
            onTap: vm.isSubmitting
                ? null
                : () async {
                    final msg = await vm.joinPlan(
                      onError: (e) => showToast(e),
                    );
                    if (msg != null && context.mounted) {
                      showToast(msg);
                    }
                  },
            child: Center(
              child: vm.isSubmitting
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
                      vm.isMember
                          ? 'Active (${vm.activePlan ?? vm.selectedPlanKey})'
                          : 'Join XLIV GO One',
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
