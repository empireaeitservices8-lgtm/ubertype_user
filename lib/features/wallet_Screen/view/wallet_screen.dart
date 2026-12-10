import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/addCard_Screen/view/add_card_screen.dart';
import 'package:zipo_user/features/booking_flow/view/payment_screen.dart';
import 'package:zipo_user/features/wallet_Screen/view_model/wallet_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late final WalletViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WalletViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchWallet(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showAddMoneySheet(WalletViewModel vm) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors().colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 24.h),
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
                  'Add money to Zipo Cash',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Choose an amount to top up instantly',
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 13.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Row(
                  children: vm.quickTopUpAmounts.map((amount) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: amount == vm.quickTopUpAmounts.last ? 0 : 10.w,
                        ),
                        child: Material(
                          color: AppColors().colorECE8FF,
                          borderRadius: BorderRadius.circular(14.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14.r),
                            onTap: () {
                              vm.addMoney(amount);
                              Navigator.pop(sheetCtx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Added ₹$amount to Zipo Cash'),
                                  backgroundColor: AppColors().color10B981,
                                ),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              child: Center(
                                child: Text(
                                  '+₹$amount',
                                  style: TextStyle(
                                    color: AppColors().color5B3DF5,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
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
            child: Consumer<WalletViewModel>(
              builder: (context, vm, _) {
                return RefreshIndicator(
                  color: AppColors().color5B3DF5,
                  onRefresh: () =>
                      vm.fetchWallet(onError: (msg) => showToast(msg)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30.h),
                        Text(
                          'Wallet',
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        if (vm.isLoading) ...[
                          SizedBox(height: 12.h),
                          LinearProgressIndicator(
                            color: AppColors().color5B3DF5,
                            backgroundColor: AppColors().colorECE8FF,
                            minHeight: 3,
                          ),
                        ],
                        SizedBox(height: 16.h),
                        _zipoCashCard(vm),
                        SizedBox(height: 24.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Payment methods',
                              style: TextStyle(
                                color: AppColors().color14112B,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AddCardScreen.routeName,
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    color: AppColors().color5B3DF5,
                                    size: 16.sp,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Add card',
                                    style: TextStyle(
                                      color: AppColors().color5B3DF5,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _paymentMethodsCard(context, vm),
                        SizedBox(height: 24.h),
                        Text(
                          'Recent transactions',
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        if (vm.transactions.isEmpty && !vm.isLoading)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.h),
                            child: Center(
                              child: Text(
                                'No recent transactions',
                                style: TextStyle(
                                  color: AppColors().color767389,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          )
                        else
                          ...vm.transactions.map(_transactionRow),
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

  Widget _zipoCashCard(WalletViewModel vm) {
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
          boxShadow: [
            BoxShadow(
              color: AppColors().color5B3DF5.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative translucent circles on the right
            Positioned(
              top: -36.r,
              right: -28.r,
              child: Container(
                width: 160.r,
                height: 160.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors().colorWhite.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              bottom: -46.r,
              right: -12.r,
              child: Container(
                width: 136.r,
                height: 136.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors().colorWhite.withValues(alpha: 0.10),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(22.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Zipo Cash',
                    style: TextStyle(
                      color: AppColors().colorWhite.withValues(alpha: 0.88),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    vm.formattedBalance,
                    style: TextStyle(
                      color: AppColors().colorWhite,
                      fontSize: 34.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Material(
                    color: AppColors().colorWhite,
                    borderRadius: BorderRadius.circular(22.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.r),
                      onTap: () => _showAddMoneySheet(vm),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 22.w,
                          vertical: 10.h,
                        ),
                        child: Text(
                          'Add money',
                          style: TextStyle(
                            color: AppColors().color5B3DF5,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

  Widget _paymentMethodsCard(BuildContext context, WalletViewModel vm) {
    if (vm.paymentMethods.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: AppColors().colorWhite,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Text(
          vm.isLoading ? 'Loading payment methods...' : 'No payment methods added',
          style: TextStyle(
            color: AppColors().color767389,
            fontSize: 13.sp,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: [
          for (int i = 0; i < vm.paymentMethods.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 66.w,
                endIndent: 16.w,
                color: AppColors().colorE5E3EE,
              ),
            _paymentMethodTile(
              context: context,
              icon: vm.paymentMethods[i].isCard
                  ? Icons.credit_card_outlined
                  : Icons.phone_outlined,
              title: vm.paymentMethods[i].displayLabel,
              subtitle: vm.paymentMethods[i].subtitle,
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentMethodTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.r),
      onTap: () {
        Navigator.pushNamed(context, PaymentScreen.routeName);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: AppColors().colorECE8FF,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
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
                    title,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 14.sp,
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

  Widget _transactionRow(WalletTransactionItem tx) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: tx.isCredit
                  ? AppColors().colorE0F7EE
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: tx.isCredit
                  ? AppColors().color10B981
                  : AppColors().color767389,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  tx.date,
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            tx.formattedAmount,
            style: TextStyle(
              color: tx.isCredit
                  ? AppColors().color10B981
                  : AppColors().color14112B,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
