import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/addCard_Screen/view/add_card_screen.dart';
import 'package:zipo_user/features/booking_flow/view/finding_driver_screen.dart';
import 'package:zipo_user/features/booking_flow/view/offers_screen.dart';
import 'package:zipo_user/features/booking_flow/view_model/payment_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class PaymentScreen extends StatefulWidget {
  static const routeName = '/PaymentScreen';

  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final PaymentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PaymentViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchPaymentOptions(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openOffersScreen(PaymentViewModel vm) async {
    final result = await Navigator.pushNamed(context, OffersScreen.routeName);
    if (!mounted) return;
    if (result is String && result.isNotEmpty) {
      vm.setAppliedPromo(result);
    }
  }

  void _showReviewSheet(PaymentViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors().colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (sheetContext) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: Consumer<PaymentViewModel>(
            builder: (_, model, __) {
              final selected = model.selectedOption;
              return SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 22.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: AppColors().colorD7D5E4,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        'Review payment',
                        style: TextStyle(
                          color: AppColors().color14112B,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Selected payment method summary
                      Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: AppColors().colorF6F5F8,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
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
                                selected?.icon ??
                                    Icons.account_balance_wallet_outlined,
                                color: AppColors().color5B3DF5,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selected?.title ?? '',
                                    style: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    selected?.subtitle ?? '',
                                    style: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              child: Text(
                                'Change',
                                style: TextStyle(
                                  color: AppColors().color5B3DF5,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // Offer row inside review sheet
                      _offerActionTile(
                        model,
                        onTap: () => _openOffersScreen(model),
                      ),
                      SizedBox(height: 16.h),
                      // Fare breakdown
                      _fareRow('Ride fare', '₹${model.baseFare}'),
                      if (model.discountAmount > 0) ...[
                        SizedBox(height: 8.h),
                        _fareRow(
                          'Offer (${model.appliedPromoCode})',
                          '-₹${model.discountAmount}',
                          valueColor: AppColors().color10B981,
                        ),
                      ],
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Divider(
                          height: 1,
                          color: AppColors().colorE5E3EE,
                        ),
                      ),
                      _fareRow(
                        'Total payable',
                        '₹${model.totalFare}',
                        isBold: true,
                      ),
                      SizedBox(height: 20.h),
                      SizedBox(
                        width: double.infinity,
                        height: 54.h,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(27.r),
                            gradient: LinearGradient(
                              colors: [
                                AppColors().color5B3DF5,
                                AppColors().color8C6BFF,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors().color5B3DF5.withValues(
                                  alpha: 0.28,
                                ),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(27.r),
                              onTap: () {
                                Navigator.pop(sheetContext);
                                Navigator.pushNamed(
                                  context,
                                  FindingDriverScreen.routeName,
                                );
                              },
                              child: Center(
                                child: Text(
                                  'Confirm & pay ₹${model.totalFare}',
                                  style: TextStyle(
                                    color: AppColors().colorWhite,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _fareRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isBold ? AppColors().color14112B : AppColors().color767389,
            fontSize: isBold ? 15.sp : 13.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors().color14112B,
            fontSize: isBold ? 16.sp : 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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
                        child: Consumer<PaymentViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 14.h),
                                _topBar(context),
                                SizedBox(height: 24.h),
                                Text(
                                  'Choose how you pay',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                ...List.generate(vm.options.length, (index) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: _paymentOptionCard(
                                      option: vm.options[index],
                                      isSelected: vm.selectedIndex == index,
                                      onTap: () {
                                        vm.selectPayment(index);
                                        _showReviewSheet(vm);
                                      },
                                    ),
                                  );
                                }),
                                SizedBox(height: 6.h),
                                _offerActionTile(
                                  vm,
                                  onTap: () => _openOffersScreen(vm),
                                ),
                                SizedBox(height: 12.h),
                                _addPaymentMethodButton(context),
                                SizedBox(height: 14.h),
                                _cardPromoBanner(),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _doneButton(vm),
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
          'Payment',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _paymentOptionCard({
    required PaymentOptionItem option,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors().colorECE8FF
              : AppColors().colorWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors().color5B3DF5
                : AppColors().colorE5E3EE,
            width: isSelected ? 1.6 : 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors().colorWhite
                    : AppColors().colorF6F5F8,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                option.icon,
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    option.subtitle,
                    style: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors().color5B3DF5
                    : AppColors().colorWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors().color5B3DF5
                      : AppColors().colorD7D5E4,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      color: AppColors().colorWhite,
                      size: 15.sp,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _offerActionTile(
    PaymentViewModel vm, {
    required VoidCallback onTap,
  }) {
    final hasPromo = vm.appliedPromoCode != null;
    return Material(
      color: hasPromo ? AppColors().colorE0F7EE : AppColors().colorF6F5F8,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(
                Icons.local_offer_outlined,
                color: hasPromo
                    ? AppColors().color10B981
                    : AppColors().color5B3DF5,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPromo
                          ? '${vm.appliedPromoCode} applied'
                          : 'Add offer / promo code',
                      style: TextStyle(
                        color: AppColors().color14112B,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hasPromo) ...[
                      SizedBox(height: 2.h),
                      Text(
                        'You save ₹${vm.discountAmount} on this ride',
                        style: TextStyle(
                          color: AppColors().color10B981,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasPromo)
                GestureDetector(
                  onTap: vm.removePromo,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors().color767389,
                      size: 18.sp,
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View offers',
                      style: TextStyle(
                        color: AppColors().color5B3DF5,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors().color5B3DF5,
                      size: 18.sp,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addPaymentMethodButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: Material(
        color: AppColors().colorECE8FF,
        borderRadius: BorderRadius.circular(26.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(26.r),
          onTap: () {
            Navigator.pushNamed(context, AddCardScreen.routeName);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                color: AppColors().color5B3DF5,
                size: 20.sp,
              ),
              SizedBox(width: 6.w),
              Text(
                'Add payment method',
                style: TextStyle(
                  color: AppColors().color5B3DF5,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardPromoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorFEF3D6,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_offer_outlined,
            color: AppColors().colorF59E0B,
            size: 20.sp,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add a card and get ₹50 off',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'On your next 2 rides',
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

  Widget _doneButton(PaymentViewModel vm) {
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
            onTap: () => _showReviewSheet(vm),
            child: Center(
              child: Text(
                'Done',
                style: TextStyle(
                  color: AppColors().colorWhite,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
