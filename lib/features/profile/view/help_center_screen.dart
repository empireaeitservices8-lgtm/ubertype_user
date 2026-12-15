import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/model/help_ticket_model.dart';
import 'package:zipo_user/features/profile/view_model/help_center_view_model.dart';
import 'package:zipo_user/features/profile/view/support_chat_screen.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class HelpCenterScreen extends StatefulWidget {
  static const routeName = '/HelpCenterScreen';

  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  late final HelpCenterViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HelpCenterViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchTickets(onError: (msg) => showToast(msg));
    });
  }

  Future<void> _openSupportChat(BuildContext context, {String? subject}) async {
    await Navigator.pushNamed(
      context,
      SupportChatScreen.routeName,
      arguments: subject,
    );
    if (mounted) {
      _viewModel.fetchTickets(onError: (msg) => showToast(msg));
    }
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
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Consumer<HelpCenterViewModel>(
                          builder: (context, vm, _) {
                            final topics = vm.filteredTopics;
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
                                SizedBox(height: 20.h),
                                _searchBar(vm),
                                SizedBox(height: 22.h),
                                Text(
                                  'Popular topics',
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                if (!vm.isLoading && topics.isEmpty)
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 14.h),
                                    child: Text(
                                      'No help topics available',
                                      style: TextStyle(
                                        color: AppColors().color767389,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  )
                                else
                                  ...List.generate(topics.length, (index) {
                                    return Column(
                                      children: [
                                        _topicRow(context, topics[index]),
                                        if (index < topics.length - 1)
                                          Divider(
                                            height: 1,
                                            indent: 54.w,
                                            color: AppColors().colorE5E3EE,
                                          ),
                                      ],
                                    );
                                  }),
                                if (vm.lastTripSummary != null &&
                                    vm.lastTripSummary!.isNotEmpty) ...[
                                  SizedBox(height: 20.h),
                                  _lastTripIssueCard(
                                    context,
                                    vm.lastTripSummary!,
                                  ),
                                ],
                                if (vm.tickets.isNotEmpty) ...[
                                  SizedBox(height: 22.h),
                                  Text(
                                    'Your support tickets',
                                    style: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  ...vm.tickets.map(_ticketCard),
                                ],
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _contactSupportButton(context),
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
          'Help',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _searchBar(HelpCenterViewModel vm) {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: AppColors().color767389,
            size: 20.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: vm.searchController,
              onChanged: vm.onSearchChanged,
              cursorColor: AppColors().color5B3DF5,
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 14.sp,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                hintText: 'Search for help',
                hintStyle: TextStyle(
                  color: AppColors().color767389.withValues(alpha: 0.75),
                  fontSize: 14.sp,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topicRow(BuildContext context, HelpTopicItem topic) {
    return InkWell(
      onTap: () => _openSupportChat(context, subject: topic.title),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: AppColors().colorECE8FF,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                topic.icon,
                color: AppColors().color5B3DF5,
                size: 19.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                topic.title,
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

  Widget _lastTripIssueCard(BuildContext context, String summary) {
    return Material(
      color: AppColors().colorECE8FF,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () => _openSupportChat(
          context,
          subject: 'Issue with last trip',
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: AppColors().color5B3DF5,
                size: 22.sp,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Issue with your last trip?',
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      summary,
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
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactSupportButton(BuildContext context) {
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
            onTap: () => _openSupportChat(
              context,
              subject: 'Need assistance',
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors().colorWhite,
                  size: 19.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Contact support',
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

  Widget _ticketCard(HelpTicketModel ticket) {
    final isOpen = ticket.status.toLowerCase() == 'open';
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppColors().colorECE8FF
                      : AppColors().colorE0F7EE,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  ticket.status.toUpperCase(),
                  style: TextStyle(
                    color: isOpen
                        ? AppColors().color5B3DF5
                        : AppColors().color10B981,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            ticket.message,
            style: TextStyle(
              color: AppColors().color767389,
              fontSize: 13.sp,
              height: 1.35,
            ),
          ),
          if (ticket.formattedDate.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              ticket.formattedDate,
              style: TextStyle(
                color: AppColors().color767389.withValues(alpha: 0.8),
                fontSize: 11.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
