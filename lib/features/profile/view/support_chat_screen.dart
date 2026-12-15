import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/view_model/support_chat_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class SupportChatScreen extends StatefulWidget {
  static const routeName = '/SupportChatScreen';

  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  late final SupportChatViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SupportChatViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String && arg.trim().isNotEmpty) {
        _viewModel.subject = arg.trim();
      }
      _viewModel.fetchTickets(onError: (msg) => showToast(msg));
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
          backgroundColor: AppColors().colorWhite,
          body: SafeArea(
            child: Consumer<SupportChatViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
                    SizedBox(height: 12.h),
                    _header(context),
                    Divider(height: 1, color: AppColors().colorE5E3EE),
                    if (vm.isLoading)
                      LinearProgressIndicator(
                        color: AppColors().color5B3DF5,
                        backgroundColor: AppColors().colorECE8FF,
                        minHeight: 2.5,
                      ),
                    Expanded(
                      child: ListView.builder(
                        controller: vm.scrollController,
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 16.h,
                        ),
                        itemCount: vm.messages.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 18.h),
                              child: Center(
                                child: Text(
                                  'Today 9:12 AM',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }
                          return _bubble(vm.messages[index - 1]);
                        },
                      ),
                    ),
                    _quickReplies(vm),
                    SizedBox(height: 12.h),
                    _composer(vm),
                    SizedBox(height: 14.h),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          Material(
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
          SizedBox(width: 12.w),
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: AppColors().color10B981,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.support_agent_rounded,
              color: AppColors().colorWhite,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'XLIV GO Support',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Online · replies in minutes',
                  style: TextStyle(
                    color: AppColors().color10B981,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(SupportMessage msg) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Align(
        alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(maxWidth: 260.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: msg.isUser
                ? AppColors().color5B3DF5
                : AppColors().colorF6F5F8,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(msg.isUser ? 18.r : 6.r),
              bottomRight: Radius.circular(msg.isUser ? 6.r : 18.r),
            ),
          ),
          child: Text(
            msg.text,
            style: TextStyle(
              color: msg.isUser
                  ? AppColors().colorWhite
                  : AppColors().color14112B,
              fontSize: 14.sp,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickReplies(SupportChatViewModel vm) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: vm.quickReplies.map((reply) {
          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: Material(
              color: AppColors().colorF6F5F8,
              borderRadius: BorderRadius.circular(19.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(19.r),
                onTap: vm.isSending
                    ? null
                    : () => vm.sendMessage(
                          preset: reply,
                          onError: (msg) => showToast(msg),
                        ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 9.h,
                  ),
                  child: Text(
                    reply,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 12.sp,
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
  }

  Widget _composer(SupportChatViewModel vm) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors().colorF6F5F8,
                borderRadius: BorderRadius.circular(24.r),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: vm.messageController,
                onSubmitted: (_) => vm.sendMessage(
                  onError: (msg) => showToast(msg),
                ),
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
                  hintText: 'Type your message...',
                  hintStyle: TextStyle(
                    color: AppColors().color767389.withValues(alpha: 0.75),
                    fontSize: 14.sp,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Material(
            color: AppColors().color5B3DF5,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: vm.isSending
                  ? null
                  : () => vm.sendMessage(
                        onError: (msg) => showToast(msg),
                      ),
              child: SizedBox(
                width: 48.r,
                height: 48.r,
                child: Center(
                  child: vm.isSending
                      ? SizedBox(
                          width: 20.r,
                          height: 20.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors().colorWhite,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.send_rounded,
                          color: AppColors().colorWhite,
                          size: 20.sp,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
