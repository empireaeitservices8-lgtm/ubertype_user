import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/features/otpVerify_Screen/view_model/otp_verify_view_model.dart';
import 'package:zipo_user/features/profile_SetupScreen/view/profile_setup_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class OtpVerifyScreenParams {
  final String phoneNumber;
  final String? rawPhoneNumber;
  final int resendInSeconds;
  final String? debugOtp;

  const OtpVerifyScreenParams({
    required this.phoneNumber,
    this.rawPhoneNumber,
    this.resendInSeconds = 30,
    this.debugOtp,
  });
}

class OtpVerifyScreen extends StatefulWidget {
  static const routeName = '/OtpVerifyScreen';

  final OtpVerifyScreenParams? params;

  const OtpVerifyScreen({super.key, this.params});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  late final OtpVerifyViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final rawPhone = widget.params?.rawPhoneNumber ??
        (widget.params?.phoneNumber ?? '').replaceAll(RegExp(r'\D'), '');
    final normalizedPhone = rawPhone.length > 10
        ? rawPhone.substring(rawPhone.length - 10)
        : rawPhone;
    _viewModel = OtpVerifyViewModel(
      phoneNumber: normalizedPhone,
      initialCountdownSeconds: widget.params?.resendInSeconds ?? 30,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phone = widget.params?.phoneNumber ?? '+91 98765 43210';

    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors().colorWhite,
          body: SafeArea(
            bottom: false,
            child: Consumer<OtpVerifyViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 16.h),
                            _backButton(context),
                            SizedBox(height: 32.h),
                            Text(
                              'Verify your number',
                              style: TextStyle(
                                color: AppColors().color14112B,
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Enter the code sent to $phone',
                              style: TextStyle(
                                color: AppColors().color767389,
                                fontSize: 14.sp,
                              ),
                            ),
                            SizedBox(height: 28.h),
                            _otpBoxes(vm),
                            if (vm.errorText != null) ...[
                              SizedBox(height: 10.h),
                              Text(
                                vm.errorText!,
                                style: TextStyle(
                                  color: AppColors().colorDE202B,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                            SizedBox(height: 20.h),
                            _resendRow(vm),
                            SizedBox(height: 24.h),
                            _verifyButton(context, vm),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),
                    _numericKeypad(vm),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return Material(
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
    );
  }

  Widget _otpBoxes(OtpVerifyViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(OtpVerifyViewModel.otpLength, (index) {
        final digit = vm.digits[index];
        final isActive = vm.currentIndex == index;
        return GestureDetector(
          onTap: () => vm.selectBox(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 74.w,
            height: 64.h,
            decoration: BoxDecoration(
              color:
                  isActive ? AppColors().colorECE8FF : AppColors().colorF6F5F8,
              borderRadius: BorderRadius.circular(14.r),
              border: isActive
                  ? Border.all(color: AppColors().color5B3DF5, width: 1.6)
                  : null,
            ),
            alignment: Alignment.center,
            child: digit.isNotEmpty
                ? Text(
                    digit,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : isActive
                    ? Container(
                        width: 2.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: AppColors().color5B3DF5,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      )
                    : const SizedBox.shrink(),
          ),
        );
      }),
    );
  }

  Widget _resendRow(OtpVerifyViewModel vm) {
    if (vm.canResend) {
      return GestureDetector(
        onTap: () => vm.resendCode(
          onSuccess: (msg) => showToast(msg),
          onError: (msg) => showToast(msg),
        ),
        child: Text(
          'Resend code',
          style: TextStyle(
            color: AppColors().color5B3DF5,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    return Text(
      'Resend code in ${vm.formattedTimer}',
      style: TextStyle(
        color: AppColors().color767389,
        fontSize: 13.sp,
      ),
    );
  }

  Widget _verifyButton(
    BuildContext context,
    OtpVerifyViewModel vm,
  ) {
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
                    if (!vm.validateOtp()) return;
                    final response = await vm.verifyOtp(
                      onError: (msg) => showToast(msg),
                    );
                    if (response != null && context.mounted) {
                      if (response.message.isNotEmpty) {
                        showToast(response.message);
                      }
                      if (response.needsProfileCompletion) {
                        Navigator.pushReplacementNamed(
                          context,
                          ProfileSetupScreen.routeName,
                        );
                      } else {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          MainScreen.routeName,
                          (route) => false,
                        );
                      }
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
                      'Verify',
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

  Widget _numericKeypad(OtpVerifyViewModel vm) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];

    return Container(
      width: double.infinity,
      color: AppColors().colorF6F5F8,
      padding: EdgeInsets.only(
        top: 18.h,
        bottom: MediaQuery.of(context).padding.bottom + 20.h,
        left: 24.w,
        right: 24.w,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: rows.map((row) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: row.map((key) {
                if (key.isEmpty) {
                  return SizedBox(width: 72.w, height: 52.h);
                }
                final isBackspace = key == '<';
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(26.r),
                    onTap: () {
                      if (isBackspace) {
                        vm.removeDigit();
                      } else {
                        vm.addDigit(key);
                      }
                    },
                    child: SizedBox(
                      width: 72.w,
                      height: 52.h,
                      child: Center(
                        child: isBackspace
                            ? Icon(
                                Icons.chevron_left_rounded,
                                color: AppColors().color14112B,
                                size: 28.sp,
                              )
                            : Text(
                                key,
                                style: TextStyle(
                                  color: AppColors().color14112B,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
