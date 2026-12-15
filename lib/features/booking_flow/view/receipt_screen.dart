import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/receipt_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class ReceiptScreen extends StatefulWidget {
  static const routeName = '/ReceiptScreen';

  const ReceiptScreen({super.key});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  late final ReceiptViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ReceiptViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      final rideId = arg is int ? arg : null;
      _viewModel.fetchReceipt(
        rideId: rideId,
        onError: (msg) => showToast(msg),
      );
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
                        child: Consumer<ReceiptViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 14.h),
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
                                _totalFareCard(vm),
                                SizedBox(height: 22.h),
                                _routeSummary(vm),
                                SizedBox(height: 24.h),
                                Text(
                                  'Fare breakdown',
                                  style: TextStyle(
                                    color: AppColors().color14112B,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                ...List.generate(vm.breakdown.length, (index) {
                                  final item = vm.breakdown[index];
                                  return Column(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item.label,
                                              style: TextStyle(
                                                color: AppColors().color767389,
                                                fontSize: 13.sp,
                                              ),
                                            ),
                                            Text(
                                              item.amount,
                                              style: TextStyle(
                                                color: AppColors().color14112B,
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(
                                        height: 1,
                                        color: AppColors().colorE5E3EE,
                                      ),
                                    ],
                                  );
                                }),
                                SizedBox(height: 18.h),
                                _paymentCard(vm),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _bottomActions(context),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: AppColors().colorF6F5F8,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: () {
              Navigator.popUntil(
                context,
                (route) =>
                    route.settings.name == MainScreen.routeName ||
                    route.isFirst,
              );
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
        Text(
          'Receipt',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Receipt link ready to share'),
                backgroundColor: AppColors().color5B3DF5,
              ),
            );
          },
          icon: Icon(
            Icons.ios_share_rounded,
            color: AppColors().color14112B,
            size: 20.sp,
          ),
        ),
      ],
    );
  }

  Widget _totalFareCard(ReceiptViewModel vm) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: AppColors().colorECE8FF,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total fare',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                vm.totalFare,
                style: TextStyle(
                  color: AppColors().color5B3DF5,
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors().colorWhite,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              vm.status,
              style: TextStyle(
                color: AppColors().color10B981,
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _routeSummary(ReceiptViewModel vm) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 6.h),
          child: Column(
            children: [
              Container(
                width: 12.r,
                height: 12.r,
                decoration: BoxDecoration(
                  color: AppColors().colorWhite,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors().color5B3DF5, width: 3),
                ),
              ),
              CustomPaint(
                size: Size(2.w, 34.h),
                painter: _ReceiptDashPainter(),
              ),
              Container(
                width: 11.r,
                height: 11.r,
                decoration: BoxDecoration(
                  color: AppColors().color14112B,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PICKUP',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.pickup,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'DROP-OFF',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.dropoff,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paymentCard(ReceiptViewModel vm) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.credit_card_outlined,
            color: AppColors().color5B3DF5,
            size: 20.sp,
          ),
          SizedBox(width: 14.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vm.paymentMethod,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.tripDateTime,
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50.h,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Receipt PDF downloaded'),
                    backgroundColor: AppColors().color5B3DF5,
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors().colorWhite,
                side: BorderSide(color: AppColors().colorE5E3EE, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors().color14112B,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'PDF',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: SizedBox(
            height: 50.h,
            child: Material(
              color: AppColors().colorECE8FF,
              borderRadius: BorderRadius.circular(25.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(25.r),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Receipt sent to your email'),
                      backgroundColor: AppColors().color10B981,
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors().color5B3DF5,
                      size: 18.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Email',
                      style: TextStyle(
                        color: AppColors().color5B3DF5,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptDashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors().colorB9A6FF
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dash = 3.0;
    const gap = 4.0;
    double y = 3.0;
    final x = size.width / 2;
    while (y < size.height - 3) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dash), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
