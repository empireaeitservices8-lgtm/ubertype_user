import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/profile/view_model/trusted_contacts_view_model.dart';
import 'package:zipo_user/utils/app_build_methods.dart';
import 'package:zipo_user/utils/colors.dart';
import 'package:zipo_user/widgets/app_custom_text_field.dart';

class TrustedContactsScreen extends StatefulWidget {
  static const routeName = '/TrustedContactsScreen';

  const TrustedContactsScreen({super.key});

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  late final TrustedContactsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TrustedContactsViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.fetchContacts(onError: (msg) => showToast(msg));
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickFromDeviceContacts(TrustedContactsViewModel vm) async {
    try {
      final granted = await FlutterContacts.requestPermission(readonly: true);
      if (!granted) {
        showToast('Please allow Contacts permission to select a contact');
        if (mounted) _showAddContactSheet(vm);
        return;
      }

      final contact = await FlutterContacts.openExternalPick();
      if (contact == null || !mounted) return;

      final fullContact = contact.phones.isNotEmpty
          ? contact
          : (await FlutterContacts.getContact(contact.id) ?? contact);

      final name = fullContact.displayName.trim();
      final digits = fullContact.phones.isNotEmpty
          ? fullContact.phones.first.number.replaceAll(RegExp(r'\D'), '')
          : '';
      final normalizedPhone =
          digits.length > 10 ? digits.substring(digits.length - 10) : digits;

      if (!mounted) return;
      _showAddContactSheet(
        vm,
        initialName: name,
        initialPhone: normalizedPhone,
      );
    } catch (_) {
      showToast('Unable to open Contacts. You can enter details manually.');
      if (mounted) _showAddContactSheet(vm);
    }
  }

  void _showAddContactSheet(
    TrustedContactsViewModel vm, {
    String initialName = '',
    String initialPhone = '',
  }) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: initialName);
    final relationCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: initialPhone);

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
                    'Add trusted contact',
                    style: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  CustomTextField(
                    padding: EdgeInsets.zero,
                    label: 'Name',
                    hint: 'e.g. Priya Sharma',
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter name'
                        : null,
                    enableRoundedBorder: true,
                    borderRadius: 14.r,
                    borderColor: AppColors().color5B3DF5,
                    enabledBorderColor: AppColors().colorE5E3EE,
                    fillColor: AppColors().colorWhite,
                    cursorColor: AppColors().color5B3DF5,
                    labelSpacing: 6.h,
                    labelStyle: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    textStyle: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                  ),
                  CustomTextField(
                    padding: EdgeInsets.only(top: 12.h),
                    label: 'Relation',
                    hint: 'e.g. Brother, Friend',
                    controller: relationCtrl,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter relation'
                        : null,
                    enableRoundedBorder: true,
                    borderRadius: 14.r,
                    borderColor: AppColors().color5B3DF5,
                    enabledBorderColor: AppColors().colorE5E3EE,
                    fillColor: AppColors().colorWhite,
                    cursorColor: AppColors().color5B3DF5,
                    labelSpacing: 6.h,
                    labelStyle: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    textStyle: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                  ),
                  CustomTextField(
                    padding: EdgeInsets.only(top: 12.h),
                    label: 'Mobile number',
                    hint: '9876543210',
                    controller: phoneCtrl,
                    kbType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (v) => (v == null || v.trim().length != 10)
                        ? 'Enter a valid 10-digit number'
                        : null,
                    enableRoundedBorder: true,
                    borderRadius: 14.r,
                    borderColor: AppColors().color5B3DF5,
                    enabledBorderColor: AppColors().colorE5E3EE,
                    fillColor: AppColors().colorWhite,
                    cursorColor: AppColors().color5B3DF5,
                    labelSpacing: 6.h,
                    labelStyle: TextStyle(
                      color: AppColors().color767389,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    textStyle: TextStyle(
                      color: AppColors().color14112B,
                      fontSize: 15.sp,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                  ),
                  SizedBox(height: 18.h),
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
                              final added = await vm.addContact(
                                name: nameCtrl.text,
                                relation: relationCtrl.text,
                                phone: phoneCtrl.text.trim(),
                                onError: (msg) => showToast(msg),
                              );
                              if (added && sheetCtx.mounted) {
                                showToast('Trusted contact added');
                                Navigator.pop(sheetCtx);
                              }
                            }
                          },
                          child: Center(
                            child: Text(
                              'Save contact',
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
      nameCtrl.dispose();
      relationCtrl.dispose();
      phoneCtrl.dispose();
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
            child: Consumer<TrustedContactsViewModel>(
              builder: (context, vm, _) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 28.h),
                      _topBar(context),
                      if (vm.isLoading || vm.isMutating) ...[
                        SizedBox(height: 12.h),
                        LinearProgressIndicator(
                          color: AppColors().color5B3DF5,
                          backgroundColor: AppColors().colorECE8FF,
                          minHeight: 3,
                        ),
                      ],
                      SizedBox(height: 22.h),
                      Text(
                        'They can follow your trips and get alerts',
                        style: TextStyle(
                          color: AppColors().color767389,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      if (!vm.isLoading && vm.contacts.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Center(
                            child: Text(
                              'No trusted contacts added yet',
                              style: TextStyle(
                                color: AppColors().color767389,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        )
                      else
                        ...List.generate(vm.contacts.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _contactCard(
                              contact: vm.contacts[index],
                              onDelete: () => vm.removeContact(
                                index,
                                onError: (msg) => showToast(msg),
                                onSuccess: (msg) => showToast(msg),
                              ),
                            ),
                          );
                        }),
                      SizedBox(height: 6.h),
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: Material(
                          color: AppColors().colorECE8FF,
                          borderRadius: BorderRadius.circular(26.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(26.r),
                            onTap: () => _pickFromDeviceContacts(vm),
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
                                  'Add a contact',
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
                      SizedBox(height: 18.h),
                      _autoShareCard(vm),
                      SizedBox(height: 16.h),
                      _alertsInfoBanner(),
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
          'Trusted contacts',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _contactCard({
    required TrustedContactItem contact,
    required VoidCallback onDelete,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorF6F5F8,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: AppColors().color5B3DF5,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              contact.initial,
              style: TextStyle(
                color: AppColors().colorWhite,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  contact.relationAndPhone,
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: AppColors().color767389,
              size: 20.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _autoShareCard(TrustedContactsViewModel vm) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors().colorE5E3EE, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Auto-share my trips',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Contacts get a link when a ride starts',
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: vm.autoShareTrips,
            onChanged: (v) => vm.toggleAutoShare(
              v,
              onError: (msg) => showToast(msg),
              onSuccess: (msg) => showToast(msg),
            ),
            activeThumbColor: AppColors().colorWhite,
            activeTrackColor: AppColors().color5B3DF5,
            inactiveThumbColor: AppColors().colorWhite,
            inactiveTrackColor: AppColors().colorD7D5E4,
          ),
        ],
      ),
    );
  }

  Widget _alertsInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors().colorE0F7EE,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors().color10B981,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerts are sent only during your trips',
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'You can pause sharing anytime',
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
}
