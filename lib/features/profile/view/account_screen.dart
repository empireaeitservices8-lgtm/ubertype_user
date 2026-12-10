import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/view_model/account_view_model.dart';
import 'package:zipo_user/features/profile/view/edit_profile_screen.dart';
import 'package:zipo_user/features/profile/view/help_center_screen.dart';
import 'package:zipo_user/features/profile/view/invite_friends_screen.dart';
import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/main_Screen/view_model/main_view_model.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/booking_flow/view/safety_toolkit_screen.dart';
import 'package:zipo_user/features/profile/view/saved_places_screen.dart';
import 'package:zipo_user/features/profile/view/settings_screen.dart';
import 'package:zipo_user/features/profile/view/zipo_one_screen.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AccountViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AccountViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchProfile(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
          'Are you sure you want to log out of your Zipo account?',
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
          backgroundColor: AppColors().colorF6F5F8,
          body: SafeArea(
            child: Consumer<AccountViewModel>(
              builder: (context, vm, _) {
                return RefreshIndicator(
                  color: AppColors().color5B3DF5,
                  onRefresh: () =>
                      vm.fetchProfile(onError: (msg) => showToast(msg)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: [
                        if (vm.isLoading)
                          Padding(
                            padding: EdgeInsets.only(top: 12.h),
                            child: LinearProgressIndicator(
                              color: AppColors().color5B3DF5,
                              backgroundColor: AppColors().colorECE8FF,
                              minHeight: 3,
                            ),
                          ),
                        SizedBox(height: vm.isLoading ? 36.h : 52.h),
                        _profileHeader(context, vm),
                        SizedBox(height: 20.h),
                        _quickActionsRow(context),
                        SizedBox(height: 16.h),
                        _zipoOneBanner(context),
                        SizedBox(height: 16.h),
                        _menuCard(context),
                        SizedBox(height: 22.h),
                        GestureDetector(
                          onTap: _confirmLogout,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            child: Text(
                              'Log out',
                              style: TextStyle(
                                color: AppColors().colorEA4335,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                      ],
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

  Widget _profileHeader(BuildContext context, AccountViewModel vm) {
    final photoUrl = vm.profilePhoto;
    final hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;

    return Row(
      children: [
        Container(
          width: 56.r,
          height: 56.r,
          decoration: BoxDecoration(
            color: AppColors().color5B3DF5,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: hasPhoto
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: photoUrl,
                    width: 56.r,
                    height: 56.r,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Text(
                      vm.userInitial,
                      style: TextStyle(
                        color: AppColors().colorWhite,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Text(
                  vm.userInitial,
                  style: TextStyle(
                    color: AppColors().colorWhite,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vm.userName,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 3.h),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: AppColors().colorF59E0B,
                    size: 16.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    vm.ratingText,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Material(
          color: AppColors().colorWhite,
          borderRadius: BorderRadius.circular(18.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(18.r),
            onTap: () async {
              await Navigator.pushNamed(context, EditProfileScreen.routeName);
              if (mounted) {
                vm.fetchProfile(onError: (msg) => showToast(msg));
              }
            },
            child: SizedBox(
              width: 42.w,
              height: 34.h,
              child: Icon(
                Icons.edit_outlined,
                color: AppColors().color5B3DF5,
                size: 18.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickActionsRow(BuildContext context) {
    final mainVm = context.read<MainViewModel>();
    return Row(
      children: [
        Expanded(
          child: _quickActionTile(
            icon: Icons.help_outline_rounded,
            label: 'Help',
            onTap: () {
              Navigator.pushNamed(context, HelpCenterScreen.routeName);
            },
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _quickActionTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Wallet',
            onTap: () => mainVm.setTab(2),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _quickActionTile(
            icon: Icons.receipt_long_outlined,
            label: 'Trips',
            onTap: () => mainVm.setTab(1),
          ),
        ),
      ],
    );
  }

  Widget _quickActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors().colorWhite,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Column(
            children: [
              Icon(
                icon,
                color: AppColors().color5B3DF5,
                size: 22.sp,
              ),
              SizedBox(height: 8.h),
              Text(
                label,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _zipoOneBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: LinearGradient(
          colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors().color5B3DF5.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () {
            Navigator.pushNamed(context, ZipoOneScreen.routeName);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors().colorF59E0B,
                  size: 24.sp,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Join Zipo One',
                        style: TextStyle(
                          color: AppColors().colorWhite,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Save 10% on every ride',
                        style: TextStyle(
                          color: AppColors().colorWhite.withValues(alpha: 0.85),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors().colorWhite,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          _menuRow(
            icon: Icons.location_on_outlined,
            title: 'Saved places',
            onTap: () => Navigator.pushNamed(
              context,
              SavedPlacesScreen.routeName,
            ),
          ),
          _menuDivider(),
          _menuRow(
            icon: Icons.local_offer_outlined,
            title: 'Offers',
            onTap: () => Navigator.pushNamed(context, OffersScreen.routeName),
          ),
          _menuDivider(),
          _menuRow(
            icon: Icons.people_outline_rounded,
            title: 'Invite friends',
            onTap: () => Navigator.pushNamed(
              context,
              InviteFriendsScreen.routeName,
            ),
          ),
          _menuDivider(),
          _menuRow(
            icon: Icons.verified_user_outlined,
            title: 'Safety',
            onTap: () => Navigator.pushNamed(
              context,
              SafetyToolkitScreen.routeName,
            ),
          ),
          _menuDivider(),
          _menuRow(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () => Navigator.pushNamed(
              context,
              SettingsScreen.routeName,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuDivider() {
    return Divider(
      height: 1,
      indent: 66.w,
      endIndent: 16.w,
      color: AppColors().colorE5E3EE,
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: AppColors().colorECE8FF,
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
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors().color767389,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}
