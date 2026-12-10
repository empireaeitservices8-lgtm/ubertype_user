import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/location_Screen/view/location_screen.dart';
import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/profile_SetupScreen/view_model/profile_setup_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class ProfileSetupScreen extends StatefulWidget {
  static const routeName = '/ProfileSetupScreen';

  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final ProfileSetupViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileSetupViewModel();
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
                        child: Consumer<ProfileSetupViewModel>(
                          builder: (context, vm, _) {
                            return Form(
                              key: vm.formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 16.h),
                                  _topBar(context),
                                  SizedBox(height: 28.h),
                                  Center(child: _avatarPicker(vm)),
                                  SizedBox(height: 12.h),
                                  Center(
                                    child: GestureDetector(
                                      onTap: vm.pickProfilePhoto,
                                      child: Text(
                                        'Add a profile photo',
                                        style: TextStyle(
                                          color: AppColors().color5B3DF5,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  CustomTextField(
                                    padding: EdgeInsets.zero,
                                    label: 'First name',
                                    hint: 'Alex',
                                    controller: vm.firstNameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    validator: vm.validateFirstName,
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    labelStyle: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textStyle: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 15.sp,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 18.h),
                                    label: 'Last name',
                                    hint: 'Morgan',
                                    controller: vm.lastNameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    validator: vm.validateLastName,
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    labelStyle: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textStyle: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 15.sp,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 18.h),
                                    label: 'Email',
                                    hint: 'alex.morgan@email.com',
                                    controller: vm.emailController,
                                    kbType: TextInputType.emailAddress,
                                    validator: vm.validateEmail,
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.mail_outline_rounded,
                                      color: AppColors().color767389,
                                      size: 20.sp,
                                    ),
                                    prefixPadding: EdgeInsets.only(
                                      left: 14.w,
                                      right: 10.w,
                                    ),
                                    labelStyle: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textStyle: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 15.sp,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  _termsRow(vm),
                                  if (vm.termsError != null) ...[
                                    SizedBox(height: 8.h),
                                    Text(
                                      vm.termsError!,
                                      style: TextStyle(
                                        color: AppColors().colorDE202B,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  SizedBox(height: 24.h),
                                  _finishButton(context, vm),
                                  SizedBox(height: 28.h),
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
                } else {
                  Navigator.pushReplacementNamed(
                    context,
                    LoginScreen.routeName,
                  );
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
          'Create profile',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _avatarPicker(ProfileSetupViewModel vm) {
    return GestureDetector(
      onTap: vm.pickProfilePhoto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 96.r,
            height: 96.r,
            decoration: BoxDecoration(
              color: AppColors().colorECE8FF,
              shape: BoxShape.circle,
              image: vm.profileImage != null
                  ? DecorationImage(
                      image: FileImage(vm.profileImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: vm.profileImage == null
                ? Icon(
                    Icons.person_outline_rounded,
                    color: AppColors().color5B3DF5,
                    size: 46.sp,
                  )
                : null,
          ),
          Positioned(
            right: -2.w,
            bottom: 0,
            child: Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                color: AppColors().color5B3DF5,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors().colorWhite, width: 2.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.camera_alt_outlined,
                color: AppColors().colorWhite,
                size: 16.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _termsRow(ProfileSetupViewModel vm) {
    return GestureDetector(
      onTap: vm.toggleTerms,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 22.r,
            height: 22.r,
            margin: EdgeInsets.only(top: 1.h),
            decoration: BoxDecoration(
              color: vm.agreedToTerms
                  ? AppColors().color5B3DF5
                  : AppColors().colorWhite,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: vm.agreedToTerms
                    ? AppColors().color5B3DF5
                    : AppColors().colorE5E3EE,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: vm.agreedToTerms
                ? Icon(
                    Icons.check_rounded,
                    color: AppColors().colorWhite,
                    size: 16.sp,
                  )
                : null,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 13.sp,
                  height: 1.4,
                ),
                children: [
                  const TextSpan(text: 'I agree to the Terms of Service and\n'),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      color: AppColors().color5B3DF5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _finishButton(
    BuildContext context,
    ProfileSetupViewModel vm,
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
                    if (!vm.validateProfile()) return;
                    FocusScope.of(context).unfocus();
                    final response = await vm.completeProfile(
                      onError: (msg) => showToast(msg),
                    );
                    if (response != null && context.mounted) {
                      if (response.message.isNotEmpty) {
                        showToast(response.message);
                      }
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        LocationScreen.routeName,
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
                          AppColors().colorWhite,
                        ),
                      ),
                    )
                  : Text(
                      'Finish setup',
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
