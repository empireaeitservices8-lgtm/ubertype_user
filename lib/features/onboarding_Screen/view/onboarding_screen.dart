import 'package:zipo_user/features/login_Screen/view/login_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zipo_user/utils/colors.dart';

class OnboardingScreen extends StatelessWidget {
  static const routeName = '/OnboardingScreen';

  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors().color1B1544,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors().color1B1544, AppColors().color2A1E6E],
            ),
          ),
          child: Stack(
            children: [
              // Large circle top-right
              Positioned(
                top: -55.h,
                right: -135.w,
                child: _circleShape(
                  360.r,
                  AppColors().color35248F.withValues(alpha: 0.9),
                ),
              ),
              // Small circle middle-left
              Positioned(
                top: 435.h,
                left: -65.w,
                child: _circleShape(
                  226.r,
                  AppColors().color35248F.withValues(alpha: 0.45),
                ),
              ),
              // Road with dashed line
              Positioned.fill(
                child: CustomPaint(painter: _RoadPainter()),
              ),
              SafeArea(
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
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 28.h),
                                _logo(),
                                const Spacer(flex: 2),
                                Center(
                                  child: SvgPicture.asset(
                                    'assets/svgs/car.svg',
                                    width: 274.w,
                                    height: 138.h,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const Spacer(flex: 3),
                                Text(
                                  'Your ride,',
                                  style: TextStyle(
                                    color: AppColors().colorWhite,
                                    fontSize: 38.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  'your way.',
                                  style: TextStyle(
                                    color: AppColors().colorB9A6FF,
                                    fontSize: 38.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'Book safe, affordable rides in seconds and track your driver in real time.',
                                  style: TextStyle(
                                    color: AppColors().colorWhite.withValues(
                                          alpha: 0.9,
                                        ),
                                    fontSize: 15.sp,
                                    height: 1.45,
                                  ),
                                ),
                                SizedBox(height: 44.h),
                                _getStartedButton(context),
                                SizedBox(height: 22.h),
                                Center(
                                  child: _loginText(context),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleShape(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _logo() {
    return Row(
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors().color8C6BFF, AppColors().color6A47F5],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            'Z',
            style: TextStyle(
              color: AppColors().colorWhite,
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          'XLIV GO',
          style: TextStyle(
            color: AppColors().colorWhite,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _getStartedButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.r),
          gradient: LinearGradient(
            colors: [AppColors().color6A47F5, AppColors().color8C6BFF],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors().color6A47F5.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(28.r),
            onTap: () {
              Navigator.pushNamed(context, LoginScreen.routeName);
            },
            child: Center(
              child: Text(
                'Get started',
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

  Widget _loginText(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, LoginScreen.routeName);
      },
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            color: AppColors().colorWhite.withValues(alpha: 0.85),
            fontSize: 14.sp,
          ),
          children: [
            const TextSpan(text: 'Already have an account? '),
            TextSpan(
              text: 'Log in',
              style: TextStyle(
                color: AppColors().colorB9A6FF,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the curved road band with a dashed centre line behind the content.
class _RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(-20, h * 0.60)
      ..quadraticBezierTo(w * 0.55, h * 0.56, w + 20, h * 0.45);

    final road = Paint()
      ..color = AppColors().color2E2470.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46;
    canvas.drawPath(path, road);

    final dash = Paint()
      ..color = AppColors().color7466C2.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const dashLen = 14.0;
    const gapLen = 12.0;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dashLen), dash);
        d += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
