import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Displays a 3D vehicle icon matching the given ride category name
/// (e.g. Bike, Auto, Premium, Go, Comfort).
class RideVehicleIcon extends StatelessWidget {
  final String categoryName;
  final double? width;
  final double? height;
  final bool isSelected;

  const RideVehicleIcon({
    super.key,
    required this.categoryName,
    this.width,
    this.height,
    this.isSelected = false,
  });

  /// Maps a ride category name from the API to its 3D PNG asset path.
  static String assetForCategory(String categoryName) {
    final normalized = categoryName.trim().toLowerCase();
    if (normalized.contains('bike') ||
        normalized.contains('moto') ||
        normalized.contains('scooter')) {
      return 'assets/images/ride_bike_3d.png';
    }
    if (normalized.contains('auto') ||
        normalized.contains('rickshaw') ||
        normalized.contains('tuk')) {
      return 'assets/images/ride_auto_3d.png';
    }
    if (normalized.contains('premium') ||
        normalized.contains('luxury') ||
        normalized.contains('exec')) {
      return 'assets/images/ride_premium_3d.png';
    }
    return 'assets/images/ride_car_3d.png';
  }

  @override
  Widget build(BuildContext context) {
    final w = width ?? 56.w;
    final h = height ?? 44.h;

    return AnimatedScale(
      scale: isSelected ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: SizedBox(
        width: w,
        height: h,
        child: Image.asset(
          assetForCategory(categoryName),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
