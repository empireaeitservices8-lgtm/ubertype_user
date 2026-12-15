import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/booking_flow/view/confirm_pickup_screen.dart';
import 'package:zipo_user/features/profile/view_model/saved_places_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class SavedPlacesScreen extends StatefulWidget {
  static const routeName = '/SavedPlacesScreen';

  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  late final SavedPlacesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SavedPlacesViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchSavedPlaces(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showAddPlaceSheet(SavedPlacesViewModel vm) {
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors().colorWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20.w,
              14.h,
              20.w,
              MediaQuery.of(sheetCtx).viewInsets.bottom + 20.h,
            ),
            child: Form(
              key: formKey,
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
                    'Add a new place',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    padding: EdgeInsets.zero,
                    label: 'Label',
                    hint: 'e.g. Parents House',
                    controller: labelCtrl,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a label'
                        : null,
                    enableRoundedBorder: true,
                    borderRadius: 14.r,
                    borderColor: AppColors().color5B3DF5,
                    enabledBorderColor: AppColors().colorE5E3EE,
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
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                  ),
                  CustomTextField(
                    padding: EdgeInsets.only(top: 14.h),
                    label: 'Address',
                    hint: 'Enter full address',
                    controller: addressCtrl,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter an address'
                        : null,
                    enableRoundedBorder: true,
                    borderRadius: 14.r,
                    borderColor: AppColors().color5B3DF5,
                    enabledBorderColor: AppColors().colorE5E3EE,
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
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26.r),
                        gradient: LinearGradient(
                          colors: [
                            AppColors().color5B3DF5,
                            AppColors().color8C6BFF,
                          ],
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(26.r),
                          onTap: () async {
                            if (formKey.currentState?.validate() ?? false) {
                              final saved = await vm.addPlace(
                                label: labelCtrl.text,
                                address: addressCtrl.text,
                                onError: (msg) => showToast(msg),
                              );
                              if (saved && sheetCtx.mounted) {
                                showToast('Place saved');
                                Navigator.pop(sheetCtx);
                              }
                            }
                          },
                          child: Center(
                            child: Text(
                              'Save place',
                              style: TextStyle(
                                color: AppColors().colorWhite,
                                fontSize: 15.sp,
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
          ),
        );
      },
    ).whenComplete(() {
      labelCtrl.dispose();
      addressCtrl.dispose();
    });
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
            child: Consumer<SavedPlacesViewModel>(
              builder: (context, vm, _) {
                return RefreshIndicator(
                  color: AppColors().color5B3DF5,
                  onRefresh: () =>
                      vm.fetchSavedPlaces(onError: (msg) => showToast(msg)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 32.h),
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
                        Text(
                          'Book faster with your favourite places',
                          style: TextStyle(
                            color: AppColors().color767389,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        if (!vm.isLoading && vm.savedPlaces.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.h),
                            child: Center(
                              child: Text(
                                vm.errorMessage ?? 'No saved places yet',
                                style: TextStyle(
                                  color: AppColors().color767389,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          )
                        else
                          ...List.generate(vm.savedPlaces.length, (index) {
                            final place = vm.savedPlaces[index];
                            return Column(
                              children: [
                                _placeRow(
                                  context: context,
                                  place: place,
                                  isSaved: true,
                                ),
                                if (index < vm.savedPlaces.length - 1)
                                  Divider(
                                    height: 1,
                                    indent: 56.w,
                                    color: AppColors().colorE5E3EE,
                                  ),
                              ],
                            );
                          }),
                      SizedBox(height: 20.h),
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: Material(
                          color: AppColors().colorECE8FF,
                          borderRadius: BorderRadius.circular(26.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(26.r),
                            onTap: () => _showAddPlaceSheet(vm),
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
                                  'Add a new place',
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
                      ),
                      if (vm.recentPlaces.isNotEmpty) ...[
                        SizedBox(height: 26.h),
                        Text(
                          'Recent',
                          style: TextStyle(
                            color: AppColors().color14112B,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        ...List.generate(vm.recentPlaces.length, (index) {
                          final place = vm.recentPlaces[index];
                          return Column(
                            children: [
                              _placeRow(
                                context: context,
                                place: place,
                                isSaved: false,
                              ),
                              if (index < vm.recentPlaces.length - 1)
                                Divider(
                                  height: 1,
                                  indent: 56.w,
                                  color: AppColors().colorE5E3EE,
                                ),
                            ],
                          );
                        }),
                      ],
                      SizedBox(height: 24.h),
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
          'Saved places',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _placeRow({
    required BuildContext context,
    required SavedPlaceItem place,
    required bool isSaved,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, ConfirmPickupScreen.routeName);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: isSaved
                    ? AppColors().colorECE8FF
                    : AppColors().colorF6F5F8,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                place.icon,
                color: isSaved
                    ? AppColors().color5B3DF5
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
                    place.label,
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    place.address,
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
}
