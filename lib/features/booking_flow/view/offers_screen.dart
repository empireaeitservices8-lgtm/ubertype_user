import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view_model/offers_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class OffersScreen extends StatefulWidget {
  static const routeName = '/OffersScreen';

  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  late final OffersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = OffersViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchOffers(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleApply(OffersViewModel vm, String code) async {
    FocusScope.of(context).unfocus();
    final arg = ModalRoute.of(context)?.settings.arguments;
    final fare = arg is String && arg.trim().isNotEmpty ? arg.trim() : '240.00';

    final result = await vm.applyCode(
      code,
      fare: fare,
      onError: (msg) => showToast(msg),
    );
    if (result != null && mounted) {
      showToast(
        'Promo code ${vm.appliedCode} applied · Saved ₹${result.discountAmount}',
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context, vm.appliedCode);
      }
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
            child: Consumer<OffersViewModel>(
              builder: (context, vm, _) {
                return RefreshIndicator(
                  color: AppColors().color5B3DF5,
                  onRefresh: () =>
                      vm.fetchOffers(onError: (msg) => showToast(msg)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 14.h),
                        _topBar(context),
                        if (vm.isLoading || vm.isApplying) ...[
                          SizedBox(height: 12.h),
                          LinearProgressIndicator(
                            color: AppColors().color5B3DF5,
                            backgroundColor: AppColors().colorECE8FF,
                            minHeight: 3,
                          ),
                        ],
                        SizedBox(height: 22.h),
                        _promoInputBar(vm),
                        SizedBox(height: 26.h),
                        Text(
                          'Available for you',
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (!vm.isLoading && vm.offers.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.h),
                            child: Center(
                              child: Text(
                                vm.errorMessage ?? 'No offers available',
                                style: TextStyle(
                                  color: AppColors().color767389,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          )
                        else
                          ...vm.offers.map(
                            (offer) => Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: _couponCard(vm, offer),
                            ),
                          ),
                        SizedBox(height: 16.h),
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
          'Offers',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _promoInputBar(OffersViewModel vm) {
    return Container(
      height: 54.h,
      padding: EdgeInsets.only(left: 14.w, right: 6.w),
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors().color5B3DF5, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_offer_outlined,
            color: AppColors().color5B3DF5,
            size: 19.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: vm.promoController,
              textCapitalization: TextCapitalization.characters,
              cursorColor: AppColors().color5B3DF5,
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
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
                hintText: 'Enter promo code',
                hintStyle: TextStyle(
                  color: AppColors().color767389.withValues(alpha: 0.75),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 10.h),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            height: 40.h,
            child: ElevatedButton(
              onPressed: vm.isApplying
                  ? null
                  : () => _handleApply(vm, vm.promoController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors().color5B3DF5,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: Text(
                'Apply',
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

  Widget _couponCard(OffersViewModel vm, PromoOfferItem offer) {
    final bgColor = switch (offer.style) {
      OfferThemeStyle.purple => AppColors().colorECE8FF,
      OfferThemeStyle.amber => AppColors().colorFEF3D6,
      OfferThemeStyle.mint => AppColors().colorE0F7EE,
    };

    final iconColor = switch (offer.style) {
      OfferThemeStyle.purple => AppColors().color5B3DF5,
      OfferThemeStyle.amber => AppColors().colorF59E0B,
      OfferThemeStyle.mint => AppColors().color10B981,
    };

    final isApplied = vm.appliedCode == offer.code;

    return ClipPath(
      clipper: _CouponTicketClipper(notchRadius: 10.r),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left coupon info
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Icon(
                            offer.icon,
                            color: iconColor,
                            size: 20.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offer.title,
                                style: TextStyle(
                                  color: AppColors().color14112B,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                offer.subtitle,
                                style: TextStyle(
                                  color: AppColors().color767389,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors().colorWhite,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        offer.code,
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              // Vertical white dashed divider
              CustomPaint(
                size: Size(2.w, double.infinity),
                painter: _VerticalDashedPainter(),
              ),
              SizedBox(width: 10.w),
              // Right Apply action
              Expanded(
                flex: 3,
                child: Center(
                  child: GestureDetector(
                    onTap: vm.isApplying
                        ? null
                        : () => _handleApply(vm, offer.code),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Text(
                        isApplied ? 'Applied' : 'Apply',
                        style: TextStyle(
                          color: isApplied
                              ? AppColors().color10B981
                              : AppColors().color5B3DF5,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponTicketClipper extends CustomClipper<Path> {
  final double notchRadius;

  const _CouponTicketClipper({required this.notchRadius});

  @override
  Path getClip(Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(18),
        ),
      );

    final leftNotch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(0, size.height / 2),
          radius: notchRadius,
        ),
      );
    final rightNotch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width, size.height / 2),
          radius: notchRadius,
        ),
      );

    final withLeft = Path.combine(PathOperation.difference, path, leftNotch);
    return Path.combine(PathOperation.difference, withLeft, rightNotch);
  }

  @override
  bool shouldReclip(covariant _CouponTicketClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius;
}

class _VerticalDashedPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors().colorWhite.withValues(alpha: 0.9)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    const dashHeight = 5.0;
    const dashSpace = 5.0;
    double y = 2.0;
    final x = size.width / 2;
    while (y < size.height - 2) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dashHeight), paint);
      y += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
