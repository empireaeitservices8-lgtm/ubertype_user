import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/features/home_Screen/view/home_screen.dart';
import 'package:zipo_user/features/main_Screen/view_model/main_view_model.dart';
import 'package:zipo_user/utils/colors.dart';

class MainScreen extends StatefulWidget {
  static const routeName = '/MainScreen';

  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final MainViewModel _viewModel;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _viewModel = MainViewModel();
    _pages = const [
      HomeScreen(),
      _TabPlaceholder(
        icon: Icons.receipt_long_outlined,
        title: 'Activity',
        subtitle: 'Your recent and upcoming rides will appear here.',
      ),
      _TabPlaceholder(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Wallet',
        subtitle: 'Manage payment methods, promo codes, and Zipo Cash.',
      ),
      _TabPlaceholder(
        icon: Icons.person_outline_rounded,
        title: 'Account',
        subtitle: 'Manage your profile, saved places, and settings.',
      ),
    ];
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
      child: Consumer<MainViewModel>(
        builder: (context, vm, _) {
          return Scaffold(
            backgroundColor: AppColors().colorWhite,
            body: IndexedStack(
              index: vm.currentIndex,
              children: _pages,
            ),
            bottomNavigationBar: _bottomNavBar(vm),
          );
        },
      ),
    );
  }

  Widget _bottomNavBar(MainViewModel vm) {
    const items = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
      (
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: 'Activity',
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        activeIcon: Icons.account_balance_wallet_rounded,
        label: 'Wallet',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Account',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors().colorWhite,
        border: Border(
          top: BorderSide(color: AppColors().colorE5E3EE, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64.h,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = vm.currentIndex == index;
              final tint = isSelected
                  ? AppColors().color5B3DF5
                  : AppColors().color767389;
              return Expanded(
                child: InkWell(
                  onTap: () => vm.setTab(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: tint,
                        size: 24.sp,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        item.label,
                        style: TextStyle(
                          color: tint,
                          fontSize: 11.sp,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TabPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors().colorWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: BoxDecoration(
                    color: AppColors().colorECE8FF,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    color: AppColors().color5B3DF5,
                    size: 34.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors().color14112B,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors().color767389,
                    fontSize: 14.sp,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
