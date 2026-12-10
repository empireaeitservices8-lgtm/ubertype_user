import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/login_Screen/view_model/login_view_model.dart';
import 'package:zipo_user/features/otpVerify_Screen/view/otp_verify_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/LoginScreen';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel();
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
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Consumer<LoginViewModel>(
                          builder: (context, vm, _) {
                            return Form(
                              key: vm.formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 16.h),
                                  _backButton(context),
                                  SizedBox(height: 32.h),
                                  Text(
                                    "What's your\nmobile number?",
                                    style: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    "We'll send a 4-digit code to verify it's you",
                                    style: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 14.sp,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 30.h),
                                  Text(
                                    'Mobile number',
                                    style: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _countryCodePicker(vm),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: CustomTextField(
                                          padding: EdgeInsets.zero,
                                          controller: vm.phoneController,
                                          focusNode: vm.phoneFocusNode,
                                          kbType: TextInputType.phone,
                                          hint: '98765 43210',
                                          validator: vm.validatePhoneField,
                                          enableRoundedBorder: true,
                                          borderRadius: 14.r,
                                          borderColor: AppColors().color5B3DF5,
                                          enabledBorderColor:
                                              AppColors().color5B3DF5,
                                          fillColor: AppColors().colorWhite,
                                          cursorColor: AppColors().color5B3DF5,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(
                                              10,
                                            ),
                                          ],
                                          textStyle: TextStyle(
                                            color: AppColors().color14112B,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                          ),
                                          hintStyle: TextStyle(
                                            color: AppColors()
                                                .color767389
                                                .withValues(alpha: 0.6),
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 16.h,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24.h),
                                  _continueButton(context, vm),
                                  SizedBox(height: 28.h),
                                  _orDivider(),
                                  SizedBox(height: 24.h),
                                  _googleButton(),
                                  SizedBox(height: 14.h),
                                  _appleButton(),
                                  const Spacer(),
                                  SizedBox(height: 24.h),
                                  Center(
                                    child: Text(
                                      'By continuing you agree to our Terms and Privacy Policy',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors().color767389,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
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

  Widget _countryCodePicker(LoginViewModel vm) {
    return Container(
      height: 54.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: vm.countryCode,
          dropdownColor: AppColors().colorWhite,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors().color767389,
            size: 20.sp,
          ),
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
          items: vm.countryCodes
              .map(
                (code) => DropdownMenuItem<String>(
                  value: code,
                  child: Text(code),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) vm.setCountryCode(val);
          },
        ),
      ),
    );
  }

  Widget _continueButton(
    BuildContext context,
    LoginViewModel vm,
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
                    if (!vm.validatePhone()) return;
                    FocusScope.of(context).unfocus();
                    final response = await vm.sendOtp(
                      onError: (msg) => showToast(msg),
                    );
                    if (response != null && context.mounted) {
                      if (response.message.isNotEmpty) {
                        showToast(response.message);
                      }
                      Navigator.pushNamed(
                        context,
                        OtpVerifyScreen.routeName,
                        arguments: OtpVerifyScreenParams(
                          phoneNumber: vm.formattedPhoneNumber,
                          rawPhoneNumber: response.phoneNumber.isNotEmpty
                              ? response.phoneNumber
                              : vm.rawPhoneNumber,
                          resendInSeconds: response.resendInSeconds,
                          debugOtp: response.debugOtp,
                        ),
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
                          AppColors().colorWhite,
                        ),
                      ),
                    )
                  : Text(
                      'Continue',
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

  Widget _orDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors().colorE5E3EE, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            'or',
            style: TextStyle(
              color: AppColors().color767389,
              fontSize: 13.sp,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors().colorE5E3EE, thickness: 1)),
      ],
    );
  }

  Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: OutlinedButton(
        onPressed: () {
          // TODO: Handle Google sign-in
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors().colorWhite,
          side: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 18.w),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 24.r,
                height: 24.r,
                decoration: BoxDecoration(
                  color: AppColors().colorEA4335,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'G',
                  style: TextStyle(
                    color: AppColors().colorWhite,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Text(
              'Continue with Google',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appleButton() {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Handle Apple sign-in
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors().color14112B,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 18.w),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 24.r,
                height: 24.r,
                decoration: BoxDecoration(
                  color: AppColors().colorWhite,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'A',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Text(
              'Continue with Apple',
              style: TextStyle(
                color: AppColors().colorWhite,
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
