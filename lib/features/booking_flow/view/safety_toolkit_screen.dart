import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view_model/safety_toolkit_view_model.dart';
import 'package:zipo_user/features/profile/view/trusted_contacts_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class SafetyToolkitScreen extends StatefulWidget {
  static const routeName = '/SafetyToolkitScreen';

  const SafetyToolkitScreen({super.key});

  @override
  State<SafetyToolkitScreen> createState() => _SafetyToolkitScreenState();
}

class _SafetyToolkitScreenState extends State<SafetyToolkitScreen> {
  late final SafetyToolkitViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SafetyToolkitViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchTrustedContactsSummary();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSos(SafetyToolkitViewModel vm) async {
    final responseMsg = await vm.triggerSos(onError: (msg) => showToast(msg));
    if (responseMsg == null || !mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors().colorWhite,
        title: Text(
          'Emergency SOS',
          style: TextStyle(
            color: AppColors().colorEA4335,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          responseMsg,
          style: TextStyle(
            color: AppColors().color767389,
            fontSize: 14.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Dismiss',
              style: TextStyle(
                color: AppColors().color5B3DF5,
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
            child: Consumer<SafetyToolkitViewModel>(
              builder: (context, vm, _) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),
                      _topBar(context),
                      SizedBox(height: 22.h),
                      Text(
                        'Tools to help you feel safe on every trip',
                        style: TextStyle(
                          color: AppColors().color767389,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _emergencySosCard(vm),
                      SizedBox(height: 20.h),
                      _safetyToolRow(
                        icon: Icons.ios_share_rounded,
                        iconBg: AppColors().colorECE8FF,
                        iconColor: AppColors().color5B3DF5,
                        title: 'Share trip status',
                        subtitle: vm.isSharingLive
                            ? 'Live trip sharing is active'
                            : 'Let family follow your ride live',
                        onTap: () {
                          vm.toggleLiveShare(
                            onError: (msg) => showToast(msg),
                            onSuccess: (active) => showToast(
                              active
                                  ? 'Live trip status shared with trusted contacts'
                                  : 'Stopped sharing live trip status',
                            ),
                          );
                        },
                      ),
                      Divider(height: 1, color: AppColors().colorE5E3EE),
                      _safetyToolRow(
                        icon: Icons.mic_none_rounded,
                        iconBg: AppColors().colorE0F7EE,
                        iconColor: AppColors().color10B981,
                        title: 'Record audio',
                        subtitle: vm.isRecordingAudio
                            ? 'Recording encrypted audio...'
                            : 'Encrypted and only shared by you',
                        onTap: vm.toggleAudioRecording,
                      ),
                      Divider(height: 1, color: AppColors().colorE5E3EE),
                      _safetyToolRow(
                        icon: Icons.people_outline_rounded,
                        iconBg: AppColors().colorECE8FF,
                        iconColor: AppColors().color5B3DF5,
                        title: 'Trusted contacts',
                        subtitle: vm.trustedContactsCount > 0
                            ? 'Auto-share trips with ${vm.trustedContactsCount} ${vm.trustedContactsCount == 1 ? 'person' : 'people'}'
                            : 'Add trusted contacts for trip alerts',
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            TrustedContactsScreen.routeName,
                          );
                          if (mounted) {
                            vm.fetchTrustedContactsSummary();
                          }
                        },
                      ),
                      Divider(height: 1, color: AppColors().colorE5E3EE),
                      _safetyToolRow(
                        icon: Icons.verified_user_outlined,
                        iconBg: AppColors().colorECE8FF,
                        iconColor: AppColors().color5B3DF5,
                        title: 'Report a safety issue',
                        subtitle: 'Tell us what happened',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'Safety support team notified',
                              ),
                              backgroundColor: AppColors().color5B3DF5,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 24.h),
                      _protectedInfoCard(),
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
          'Safety toolkit',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _emergencySosCard(SafetyToolkitViewModel vm) {
    return Material(
      color: AppColors().colorFDE8E8,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onLongPress: vm.isSendingSos ? null : () => _handleSos(vm),
        onTap: () {
          showToast('Press and hold SOS for emergency help');
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Container(
                width: 50.r,
                height: 50.r,
                decoration: BoxDecoration(
                  color: AppColors().colorEA4335,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'SOS',
                  style: TextStyle(
                    color: AppColors().colorWhite,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency help',
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Call 112 and share your live location',
                      style: TextStyle(
                        color: AppColors().color767389,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Tap and hold for 3 seconds',
                      style: TextStyle(
                        color: AppColors().colorEA4335,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _safetyToolRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 20.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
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

  Widget _protectedInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors().colorECE8FF,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors().color5B3DF5,
            size: 22.sp,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Every trip is protected',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'PIN verification and driver ID checks',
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
}
