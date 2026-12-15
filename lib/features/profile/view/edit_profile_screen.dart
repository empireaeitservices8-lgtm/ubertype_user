import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/view_model/edit_profile_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  static const routeName = '/EditProfileScreen';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final EditProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EditProfileViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchProfile(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showLanguageSheet(EditProfileViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors().colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose language',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 12.h),
                ...vm.languages.map((lang) {
                  final isSelected = vm.languageController.text == lang;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      lang,
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 15.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            color: AppColors().color5B3DF5,
                          )
                        : null,
                    onTap: () {
                      vm.setLanguage(lang);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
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
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Consumer<EditProfileViewModel>(
                          builder: (context, vm, _) {
                            return Form(
                              key: vm.formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 32.h),
                                  _topBar(context),
                                  if (vm.isLoading) ...[
                                    SizedBox(height: 12.h),
                                    LinearProgressIndicator(
                                      color: AppColors().color5B3DF5,
                                      backgroundColor: AppColors().colorECE8FF,
                                      minHeight: 3,
                                    ),
                                  ],
                                  SizedBox(height: 26.h),
                                  Center(child: _avatarPicker(vm)),
                                  SizedBox(height: 28.h),
                                  CustomTextField(
                                    padding: EdgeInsets.zero,
                                    label: 'Full name',
                                    hint: 'Full name',
                                    controller: vm.fullNameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    onChanged: vm.onNameChanged,
                                    validator: vm.validateFullName,
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().color5B3DF5,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.person_outline_rounded,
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
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 16.h),
                                    label: 'Mobile number',
                                    controller: vm.phoneController,
                                    isEnabled: false,
                                    onClick: () {},
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.phone_outlined,
                                      color: AppColors().color767389,
                                      size: 20.sp,
                                    ),
                                    prefixPadding: EdgeInsets.only(
                                      left: 14.w,
                                      right: 10.w,
                                    ),
                                    suffixWidgetWidth: 92.w,
                                    suffixWidget: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors().colorE0F7EE,
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: Text(
                                        'Verified',
                                        style: TextStyle(
                                          color: AppColors().color10B981,
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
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
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 16.h),
                                    label: 'Email',
                                    hint: 'Email address',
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
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 16.h),
                                    label: 'Language',
                                    controller: vm.languageController,
                                    isEnabled: false,
                                    onClick: () => _showLanguageSheet(vm),
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.language_rounded,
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
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  const Spacer(),
                                  SizedBox(height: 24.h),
                                  _saveChangesButton(context, vm),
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
          'Edit profile',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _avatarPicker(EditProfileViewModel vm) {
    final photoUrl = vm.profilePhotoUrl;
    final hasNetworkPhoto =
        vm.profileImage == null && photoUrl != null && photoUrl.trim().isNotEmpty;

    return GestureDetector(
      onTap: vm.pickProfilePhoto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 88.r,
            height: 88.r,
            decoration: BoxDecoration(
              color: AppColors().color5B3DF5,
              shape: BoxShape.circle,
              image: vm.profileImage != null
                  ? DecorationImage(
                      image: FileImage(vm.profileImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: vm.profileImage != null
                ? null
                : hasNetworkPhoto
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: photoUrl,
                          width: 88.r,
                          height: 88.r,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Text(
                            vm.userInitial,
                            style: TextStyle(
                              color: AppColors().colorWhite,
                              fontSize: 34.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        vm.userInitial,
                        style: TextStyle(
                          color: AppColors().colorWhite,
                          fontSize: 34.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
          ),
          Positioned(
            right: -2.w,
            bottom: 0,
            child: Container(
              width: 30.r,
              height: 30.r,
              decoration: BoxDecoration(
                color: AppColors().color5B3DF5,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors().colorWhite, width: 2.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.camera_alt_outlined,
                color: AppColors().colorWhite,
                size: 15.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveChangesButton(BuildContext context, EditProfileViewModel vm) {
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
            onTap: vm.isSaving
                ? null
                : () async {
                    if (!vm.validateForm()) return;
                    FocusScope.of(context).unfocus();
                    final updated = await vm.saveProfile(
                      onError: (msg) => showToast(msg),
                    );
                    if (updated != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Profile updated'),
                          backgroundColor: AppColors().color10B981,
                        ),
                      );
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    }
                  },
            child: Center(
              child: vm.isSaving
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
                      'Save changes',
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
