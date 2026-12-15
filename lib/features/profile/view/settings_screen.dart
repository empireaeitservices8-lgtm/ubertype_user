import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/profile/view_model/settings_view_model.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/SettingsScreen';

  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchSettings(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showLanguageSheet(SettingsViewModel vm) {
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
                  final isSelected = vm.selectedLanguage == lang;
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
                      Navigator.pop(ctx);
                      vm.setLanguage(
                        lang,
                        onError: (msg) => showToast(msg),
                        onSuccess: () => showToast('Language updated to $lang'),
                      );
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

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors().colorWhite,
        title: Text(
          'Log out?',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to log out of your XLIV GO account?',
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
              style: TextStyle(
                color: AppColors().color767389,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await SpHelper.clearAll();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                LoginScreen.routeName,
                (route) => false,
              );
            },
            child: Text(
              'Log out',
              style: TextStyle(
                color: AppColors().colorEA4335,
                fontWeight: FontWeight.w700,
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
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Consumer<SettingsViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 32.h),
                                _topBar(context),
                                if (vm.isLoading || vm.isUpdating) ...[
                                  SizedBox(height: 12.h),
                                  LinearProgressIndicator(
                                    color: AppColors().color5B3DF5,
                                    backgroundColor: AppColors().colorECE8FF,
                                    minHeight: 3,
                                  ),
                                ],
                                SizedBox(height: 24.h),
                                _sectionLabel('Preferences'),
                                SizedBox(height: 10.h),
                                _preferencesCard(vm),
                                SizedBox(height: 24.h),
                                _sectionLabel('General'),
                                SizedBox(height: 10.h),
                                _generalCard(context, vm),
                                SizedBox(height: 26.h),
                                _logoutRow(),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                Center(
                                  child: Text(
                                    'XLIV GO v2.4.0',
                                    style: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.7,
                                      ),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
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
          'Settings',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors().color767389,
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _preferencesCard(SettingsViewModel vm) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          _toggleRow(
            icon: Icons.notifications_none_rounded,
            title: 'Push notifications',
            value: vm.pushNotifications,
            onChanged: (v) =>
                vm.togglePushNotifications(v, onError: (msg) => showToast(msg)),
          ),
          _toggleRow(
            icon: Icons.visibility_outlined,
            title: 'Dark mode',
            value: vm.darkMode,
            onChanged: (v) =>
                vm.toggleDarkMode(v, onError: (msg) => showToast(msg)),
          ),
          _toggleRow(
            icon: Icons.location_on_outlined,
            title: 'Share live location',
            value: vm.shareLiveLocation,
            onChanged: (v) =>
                vm.toggleShareLiveLocation(v, onError: (msg) => showToast(msg)),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: AppColors().colorWhite,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: AppColors().color5B3DF5,
              size: 19.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors().colorWhite,
            activeTrackColor: AppColors().color5B3DF5,
            inactiveThumbColor: AppColors().colorWhite,
            inactiveTrackColor: AppColors().colorD7D5E4,
          ),
        ],
      ),
    );
  }

  Widget _generalCard(BuildContext context, SettingsViewModel vm) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          _generalRow(
            icon: Icons.language_rounded,
            title: 'Language',
            trailing: Text(
              vm.selectedLanguage,
              style: TextStyle(
                color: AppColors().color767389,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () => _showLanguageSheet(vm),
          ),
          _generalRow(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy',
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: AppColors().color767389,
              size: 20.sp,
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Opening Privacy Policy'),
                  backgroundColor: AppColors().color5B3DF5,
                ),
              );
            },
          ),
          _generalRow(
            icon: Icons.info_outline_rounded,
            title: 'Terms & conditions',
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: AppColors().color767389,
              size: 20.sp,
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Opening Terms & conditions'),
                  backgroundColor: AppColors().color5B3DF5,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _generalRow({
    required IconData icon,
    required String title,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: AppColors().colorWhite,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: AppColors().color5B3DF5,
                size: 19.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _logoutRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: _confirmLogout,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: AppColors().colorFDE8E8,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.logout_rounded,
                color: AppColors().colorEA4335,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Text(
              'Log out',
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
