import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/payment_Screen/view/payment_screen.dart';
import 'package:zipo_user/features/scheduleRide_Screen/view_model/schedule_ride_view_model.dart';
import 'package:zipo_user/utils/colors.dart';

class ScheduleRideScreen extends StatefulWidget {
  static const routeName = '/ScheduleRideScreen';

  const ScheduleRideScreen({super.key});

  @override
  State<ScheduleRideScreen> createState() => _ScheduleRideScreenState();
}

class _ScheduleRideScreenState extends State<ScheduleRideScreen> {
  late final ScheduleRideViewModel _viewModel;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late final FixedExtentScrollController _periodController;

  @override
  void initState() {
    super.initState();
    _viewModel = ScheduleRideViewModel();
    _hourController = FixedExtentScrollController(
      initialItem: _viewModel.selectedHourIndex,
    );
    _minuteController = FixedExtentScrollController(
      initialItem: _viewModel.selectedMinuteIndex,
    );
    _periodController = FixedExtentScrollController(
      initialItem: _viewModel.selectedPeriodIndex,
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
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
                        child: Consumer<ScheduleRideViewModel>(
                          builder: (context, vm, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 14.h),
                                _topBar(context),
                                SizedBox(height: 24.h),
                                Text(
                                  'Pick a date & time',
                                  style: TextStyle(
                                    color: AppColors().color767389,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                _dateStrip(vm),
                                SizedBox(height: 22.h),
                                _timeWheelPicker(vm),
                                SizedBox(height: 22.h),
                                _pickupSummaryCard(vm),
                                SizedBox(height: 14.h),
                                _freeCancellationBanner(),
                                const Spacer(),
                                SizedBox(height: 24.h),
                                _setPickupButton(context, vm),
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
          'Schedule a ride',
          style: TextStyle(
            color: AppColors().color14112B,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _dateStrip(ScheduleRideViewModel vm) {
    return Row(
      children: List.generate(vm.days.length, (index) {
        final day = vm.days[index];
        final isSelected = vm.selectedDayIndex == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == vm.days.length - 1 ? 0 : 8.w,
            ),
            child: GestureDetector(
              onTap: () => vm.selectDay(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors().color5B3DF5
                      : AppColors().colorF6F5F8,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      day.weekdayLabel,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors().colorWhite.withValues(alpha: 0.85)
                            : AppColors().color767389,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      day.dayNumber,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors().colorWhite
                            : AppColors().color14112B,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _timeWheelPicker(ScheduleRideViewModel vm) {
    final itemExtent = 46.h;
    return SizedBox(
      height: itemExtent * 4.2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Center selection highlight bar
          Container(
            height: 50.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors().colorECE8FF,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          Row(
            children: [
              // Hour wheel
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: _hourController,
                  itemExtent: itemExtent,
                  perspective: 0.002,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: vm.selectHour,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: vm.hours.length,
                    builder: (_, index) {
                      final isSelected = vm.selectedHourIndex == index;
                      return Center(
                        child: Text(
                          '${vm.hours[index]}',
                          style: TextStyle(
                            color: isSelected
                                ? AppColors().color5B3DF5
                                : AppColors().color767389.withValues(
                                    alpha: 0.65,
                                  ),
                            fontSize: isSelected ? 22.sp : 16.sp,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Minute wheel
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: _minuteController,
                  itemExtent: itemExtent,
                  perspective: 0.002,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: vm.selectMinute,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: vm.minutes.length,
                    builder: (_, index) {
                      final isSelected = vm.selectedMinuteIndex == index;
                      return Center(
                        child: Text(
                          vm.minutes[index],
                          style: TextStyle(
                            color: isSelected
                                ? AppColors().color5B3DF5
                                : AppColors().color767389.withValues(
                                    alpha: 0.65,
                                  ),
                            fontSize: isSelected ? 22.sp : 16.sp,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // AM/PM wheel
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: _periodController,
                  itemExtent: itemExtent,
                  perspective: 0.002,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: vm.selectPeriod,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: vm.periods.length,
                    builder: (_, index) {
                      final isSelected = vm.selectedPeriodIndex == index;
                      return Center(
                        child: Text(
                          vm.periods[index],
                          style: TextStyle(
                            color: isSelected
                                ? AppColors().color5B3DF5
                                : AppColors().color767389.withValues(
                                    alpha: 0.65,
                                  ),
                            fontSize: isSelected ? 20.sp : 15.sp,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pickupSummaryCard(ScheduleRideViewModel vm) {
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
            Icons.calendar_today_outlined,
            color: AppColors().color5B3DF5,
            size: 20.sp,
          ),
          SizedBox(width: 14.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pickup · ${vm.formattedDate}',
                style: TextStyle(
                  color: AppColors().color767389,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                vm.formattedTime,
                style: TextStyle(
                  color: AppColors().color14112B,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _freeCancellationBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors().colorE0F7EE,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors().color10B981,
            size: 18.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Free cancellation until 1 hour before',
              style: TextStyle(
                color: AppColors().color14112B,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _setPickupButton(BuildContext context, ScheduleRideViewModel vm) {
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
            onTap: () {
              Navigator.pushNamed(context, PaymentScreen.routeName);
            },
            child: Center(
              child: Text(
                'Set pickup time',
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
