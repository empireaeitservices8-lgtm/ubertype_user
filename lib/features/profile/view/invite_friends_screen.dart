import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zipo_user/features/profile/view_model/invite_friends_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class InviteFriendsScreen extends StatefulWidget {
  static const routeName = '/InviteFriendsScreen';

  const InviteFriendsScreen({super.key});

  @override
  State<InviteFriendsScreen> createState() => _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends State<InviteFriendsScreen> {
  late final InviteFriendsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = InviteFriendsViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchReferral(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _copyCode(String code) async {
    if (code.trim().isEmpty) {
      showToast('Referral code is not available yet');
      return;
    }
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    showToast('Copied $code to clipboard');
  }

  Future<void> _shareOnWhatsApp(String code) async {
    if (code.trim().isEmpty) {
      showToast('Referral code is not available yet');
      return;
    }
    final message =
        'Join me on XLIV GO! Use my invite code $code and get ₹100 off your first ride.';
    final encoded = Uri.encodeComponent(message);
    final whatsappUri = Uri.parse('whatsapp://send?text=$encoded');
    final webUri = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await launchUrl(whatsappUri, mode: LaunchMode.externalApplication)) {
        return;
      }
      if (await launchUrl(webUri, mode: LaunchMode.externalApplication)) {
        return;
      }
      await Clipboard.setData(ClipboardData(text: code));
      showToast('WhatsApp not found. Invite code copied!');
    } catch (_) {
      try {
        if (await launchUrl(webUri, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (_) {}
      await Clipboard.setData(ClipboardData(text: code));
      showToast('Unable to open WhatsApp. Invite code copied!');
    }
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
                        child: Consumer<InviteFriendsViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 28.h),
                                _topBar(context),
                                if (vm.isLoading) ...[
                                  SizedBox(height: 12.h),
                                  LinearProgressIndicator(
                                    color: AppColors().color5B3DF5,
                                    backgroundColor: AppColors().colorECE8FF,
                                    minHeight: 3,
                                  ),
                                ],
                                SizedBox(height: 22.h),
                                _heroCard(vm),
                                SizedBox(height: 18.h),
                                _referralCodeCard(vm),
                                SizedBox(height: 26.h),
                                Text(
                                  'How it works',
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                ...List.generate(vm.steps.length, (index) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 14.h),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 30.r,
                                          height: 30.r,
                                          decoration: BoxDecoration(
                                            color: AppColors().colorECE8FF,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              color: AppColors().color5B3DF5,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Text(
                                            vm.steps[index],
                                            style: TextStyle(
                                              color: AppColors().color767389,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _shareInviteButton(vm),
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
          'Invite friends',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _heroCard(InviteFriendsViewModel vm) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors().color5B3DF5, AppColors().color8C6BFF],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40.r,
              right: -30.r,
              child: Container(
                width: 170.r,
                height: 170.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors().colorWhite.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
              child: Column(
                children: [
                  Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColors().colorWhite,
                    size: 40.sp,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    vm.heroTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors().colorWhite,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    vm.heroSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors().colorWhite.withValues(alpha: 0.88),
                      fontSize: 13.sp,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _referralCodeCard(InviteFriendsViewModel vm) {
    return Container(
      padding: EdgeInsets.only(left: 18.w, right: 8.w, top: 8.h, bottom: 8.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              vm.referralCode.isNotEmpty
                  ? vm.referralCode
                  : (vm.isLoading ? 'Loading...' : '—'),
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          SizedBox(
            height: 38.h,
            child: ElevatedButton(
              onPressed: () => _copyCode(vm.referralCode),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors().color5B3DF5,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(19.r),
                ),
              ),
              child: Text(
                'Copy',
                style: TextStyle(
                  color: AppColors().colorWhite,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shareInviteButton(InviteFriendsViewModel vm) {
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
            onTap: () => _shareOnWhatsApp(vm.referralCode),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.ios_share_rounded,
                  color: AppColors().colorWhite,
                  size: 19.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Share invite link',
                  style: TextStyle(
                    color: AppColors().colorWhite,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
