import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/model/booking_session.dart';
import 'package:zipo_user/features/booking_flow/view_model/chat_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = '/ChatScreen';

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChatViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchMessages(onError: (msg) => showToast(msg));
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
            child: Consumer<ChatViewModel>(
              builder: (context, vm, _) {
                return Column(
                  children: [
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
                                  'Today 8:32 AM',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }
                          final msg = vm.messages[index - 1];
                          final isLast = index == vm.messages.length;
                          return _messageBubble(msg, showSeen: isLast && msg.isMe);
                        },
                      ),
                    ),
                    _quickRepliesRow(vm),
                    SizedBox(height: 12.h),
                    _messageComposer(vm),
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
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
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
              color: AppColors().color5B3DF5,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'D',
              style: TextStyle(
                color: AppColors().colorWhite,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BookingSession.instance.driverName.isNotEmpty
                      ? BookingSession.instance.driverName
                      : 'Driver',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  BookingSession.instance.driverVehicle,
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: AppColors().colorECE8FF,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                    'Calling ${BookingSession.instance.driverName.isNotEmpty ? BookingSession.instance.driverName : 'driver'}...',
                  ),
                    backgroundColor: AppColors().color5B3DF5,
                  ),
                );
              },
              child: SizedBox(
                width: 40.r,
                height: 40.r,
                child: Icon(
                  Icons.phone_outlined,
                  color: AppColors().color5B3DF5,
                  size: 19.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(ChatMessage msg, {required bool showSeen}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Column(
        crossAxisAlignment:
            msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: 260.w),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: msg.isMe
                  ? AppColors().color5B3DF5
                  : AppColors().colorF6F5F8,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.r),
                topRight: Radius.circular(18.r),
                bottomLeft: Radius.circular(msg.isMe ? 18.r : 6.r),
                bottomRight: Radius.circular(msg.isMe ? 6.r : 18.r),
              ),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: msg.isMe
                    ? AppColors().colorWhite
                    : AppColors().color14112B,
                fontSize: 14.sp,
                height: 1.35,
              ),
            ),
          ),
          if (showSeen && msg.isSeen) ...[
            SizedBox(height: 4.h),
            Text(
              'Seen',
              style: TextStyle(
                color: AppColors().color767389,
                fontSize: 11.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickRepliesRow(ChatViewModel vm) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: vm.quickReplies.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, index) {
          final reply = vm.quickReplies[index];
          return Material(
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
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: Center(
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
        },
      ),
    );
  }

  Widget _messageComposer(ChatViewModel vm) {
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
                  hintText: 'Message driver...',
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
