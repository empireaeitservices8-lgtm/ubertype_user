import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/notifications_Screen/view_model/notifications_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class NotificationsScreen extends StatefulWidget {
  static const routeName = '/NotificationsScreen';

  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NotificationsViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchNotifications(onError: (msg) => showToast(msg));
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
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors().colorF6F5F8,
          body: SafeArea(
            child: Consumer<NotificationsViewModel>(
              builder: (context, vm, _) {
                return RefreshIndicator(
                  color: AppColors().color5B3DF5,
                  onRefresh: () =>
                      vm.fetchNotifications(onError: (msg) => showToast(msg)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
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
                        if (!vm.isLoading && vm.items.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 80.h),
                            child: Center(
                              child: Text(
                                vm.errorMessage ?? 'No notifications yet',
                                style: TextStyle(
                                  color: AppColors().color767389,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            'Recent',
                            style: TextStyle(
                              color: AppColors().color767389,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          ...List.generate(vm.items.length, (index) {
                            final item = vm.items[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _notificationCard(
                                context: context,
                                item: item,
                                onTap: () {
                                  vm.markRead(index);
                                  if (item.targetRoute != null) {
                                    Navigator.pushNamed(
                                      context,
                                      item.targetRoute!,
                                    );
                                  }
                                },
                              ),
                            );
                          }),
                        ],
                        SizedBox(height: 20.h),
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

  Widget _topBar(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: AppColors().colorWhite,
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
          'Notifications',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _notificationCard({
    required BuildContext context,
    required AppNotificationItem item,
    required VoidCallback onTap,
  }) {
    final badgeBg = switch (item.style) {
      NotificationBadgeStyle.purple => AppColors().colorECE8FF,
      NotificationBadgeStyle.amber => AppColors().colorFEF3D6,
      NotificationBadgeStyle.mint => AppColors().colorE0F7EE,
      NotificationBadgeStyle.neutral => AppColors().colorF6F5F8,
    };

    final iconColor = switch (item.style) {
      NotificationBadgeStyle.purple => AppColors().color5B3DF5,
      NotificationBadgeStyle.amber => AppColors().colorF59E0B,
      NotificationBadgeStyle.mint => AppColors().color10B981,
      NotificationBadgeStyle.neutral => AppColors().color767389,
    };

    return Material(
      color: AppColors().colorWhite,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  item.icon,
                  color: iconColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              color: AppColors().color14112B,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (item.isUnread) ...[
                          SizedBox(width: 8.w),
                          Container(
                            width: 9.r,
                            height: 9.r,
                            decoration: BoxDecoration(
                              color: AppColors().color5B3DF5,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        color: AppColors().color767389,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.time,
                      style: TextStyle(
                        color: AppColors().color767389.withValues(alpha: 0.75),
                        fontSize: 11.sp,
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
}
