import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/addCard_Screen/view_model/add_card_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class AddCardScreen extends StatefulWidget {
  static const routeName = '/AddCardScreen';

  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  late final AddCardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AddCardViewModel();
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
                        child: Consumer<AddCardViewModel>(
                          builder: (context, vm, _) {
                            return Form(
                              key: vm.formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 14.h),
                                  _topBar(context),
                                  SizedBox(height: 20.h),
                                  _cardPreview(vm),
                                  SizedBox(height: 24.h),
                                  CustomTextField(
                                    padding: EdgeInsets.zero,
                                    label: 'Card number',
                                    hint: '1234 5678 9012 3456',
                                    controller: vm.cardNumberController,
                                    kbType: TextInputType.number,
                                    onChanged: vm.onFieldChanged,
                                    validator: vm.validateCardNumber,
                                    inputFormatters: [
                                      CardNumberInputFormatter(),
                                    ],
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().color5B3DF5,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.credit_card_outlined,
                                      color: AppColors().color767389,
                                      size: 20.sp,
                                    ),
                                    prefixPadding: EdgeInsets.only(
                                      left: 14.w,
                                      right: 10.w,
                                    ),
                                    labelStyle: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textStyle: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.65,
                                      ),
                                      fontSize: 15.sp,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: CustomTextField(
                                          padding: EdgeInsets.zero,
                                          label: 'Expiry',
                                          hint: 'MM/YY',
                                          controller: vm.expiryController,
                                          kbType: TextInputType.number,
                                          onChanged: vm.onFieldChanged,
                                          validator: vm.validateExpiry,
                                          inputFormatters: [
                                            ExpiryDateInputFormatter(),
                                          ],
                                          enableRoundedBorder: true,
                                          borderRadius: 14.r,
                                          borderColor: AppColors().color5B3DF5,
                                          enabledBorderColor:
                                              AppColors().colorE5E3EE,
                                          fillColor: AppColors().colorWhite,
                                          cursorColor: AppColors().color5B3DF5,
                                          labelSpacing: 8.h,
                                          labelStyle: TextStyle(
                                            color: AppColors().color767389,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          textStyle: TextStyle(
                                            color: AppColors().color14112B,
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          hintStyle: TextStyle(
                                            color: AppColors()
                                                .color767389
                                                .withValues(alpha: 0.65),
                                            fontSize: 15.sp,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 16.h,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 14.w),
                                      Expanded(
                                        child: CustomTextField(
                                          padding: EdgeInsets.zero,
                                          label: 'CVV',
                                          hint: '•••',
                                          controller: vm.cvvController,
                                          kbType: TextInputType.number,
                                          obscureText: true,
                                          validator: vm.validateCvv,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(4),
                                          ],
                                          enableRoundedBorder: true,
                                          borderRadius: 14.r,
                                          borderColor: AppColors().color5B3DF5,
                                          enabledBorderColor:
                                              AppColors().colorE5E3EE,
                                          fillColor: AppColors().colorWhite,
                                          cursorColor: AppColors().color5B3DF5,
                                          labelSpacing: 8.h,
                                          labelStyle: TextStyle(
                                            color: AppColors().color767389,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          textStyle: TextStyle(
                                            color: AppColors().color14112B,
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          hintStyle: TextStyle(
                                            color: AppColors()
                                                .color767389
                                                .withValues(alpha: 0.65),
                                            fontSize: 15.sp,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 16.h,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  CustomTextField(
                                    padding: EdgeInsets.only(top: 16.h),
                                    label: 'Name on card',
                                    hint: 'Cardholder name',
                                    controller: vm.nameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    onChanged: vm.onFieldChanged,
                                    validator: vm.validateName,
                                    enableRoundedBorder: true,
                                    borderRadius: 14.r,
                                    borderColor: AppColors().color5B3DF5,
                                    enabledBorderColor: AppColors().colorE5E3EE,
                                    fillColor: AppColors().colorWhite,
                                    cursorColor: AppColors().color5B3DF5,
                                    labelSpacing: 8.h,
                                    prefixWidget: Icon(
                                      Icons.person_outline_rounded,
                                      color: AppColors().color767389,
                                      size: 20.sp,
                                    ),
                                    prefixPadding: EdgeInsets.only(
                                      left: 14.w,
                                      right: 10.w,
                                    ),
                                    labelStyle: TextStyle(
                                      color: AppColors().color767389,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textStyle: TextStyle(
                                      color: AppColors().color14112B,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    hintStyle: TextStyle(
                                      color: AppColors().color767389.withValues(
                                        alpha: 0.65,
                                      ),
                                      fontSize: 15.sp,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 16.h,
                                    ),
                                  ),
                                  SizedBox(height: 22.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Save this card for future rides',
                                        style: TextStyle(
                                          color: AppColors().color767389,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Switch(
                                        value: vm.saveForFuture,
                                        onChanged: vm.toggleSaveForFuture,
                                        activeThumbColor:
                                            AppColors().colorWhite,
                                        activeTrackColor:
                                            AppColors().color5B3DF5,
                                        inactiveThumbColor:
                                            AppColors().colorWhite,
                                        inactiveTrackColor:
                                            AppColors().colorD7D5E4,
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  SizedBox(height: 24.h),
                                  _saveCardButton(context, vm),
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
          'Add card',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _cardPreview(AddCardViewModel vm) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        width: double.infinity,
        height: 196.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors().color1B1544, AppColors().color2A1E6E],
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
                  color: AppColors().color35248F.withValues(alpha: 0.9),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(22.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // EMV gold chip
                  Container(
                    width: 44.w,
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: AppColors().colorF59E0B,
                      borderRadius: BorderRadius.circular(7.r),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    vm.displayCardNumber,
                    style: TextStyle(
                      color: AppColors().colorWhite,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          vm.displayHolderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors().colorWhite.withValues(
                              alpha: 0.85,
                            ),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Text(
                        vm.displayExpiry,
                        style: TextStyle(
                          color: AppColors().colorWhite.withValues(alpha: 0.85),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _saveCardButton(BuildContext context, AddCardViewModel vm) {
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
            onTap: vm.isLoading
                ? null
                : () async {
                    if (!vm.validateForm()) return;
                    FocusScope.of(context).unfocus();
                    final saved = await vm.saveCard(
                      onError: (msg) => showToast(msg),
                    );
                    if (saved && context.mounted) {
                      showToast('Card saved successfully');
                      if (Navigator.canPop(context)) Navigator.pop(context, true);
                    }
                  },
            child: Center(
              child: vm.isLoading
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors().colorWhite,
                        ),
                      ),
                    )
                  : Text(
                      'Save card',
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
