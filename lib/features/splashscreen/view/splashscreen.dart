import 'dart:async';

import 'package:zipo_user/features/login_Screen/view/login_screen.dart';
import 'package:zipo_user/features/main_Screen/view/main_screen.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/providers/theme_provider.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:zipo_user/utils/colors.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/SplashScreen';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<double> _taglineFade;
  late final Animation<double> _carProgress;
  late final Animation<double> _carFade;
  late final Animation<double> _loaderProgress;

  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ThemeProvider>().applySavedTheme(context);
    });

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
      ),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.22, 0.50, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.22, 0.48, curve: Curves.easeOut),
      ),
    );

    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.38, 0.62, curve: Curves.easeOut),
      ),
    );

    _carProgress = Tween<double>(begin: -1.1, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.30, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _carFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.30, 0.50, curve: Curves.easeIn),
      ),
    );

    _loaderProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.10, 1.0, curve: Curves.easeInOut),
      ),
    );

    _mainController.forward();

    _navTimer = Timer(const Duration(seconds: 3), () async {
      final token = await SpHelper.getString(sp_keys.keyToken);
      if (!mounted) return;
      if (token != null && token.trim().isNotEmpty) {
        Navigator.pushReplacementNamed(context, MainScreen.routeName);
      } else {
        Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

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
              // Animated top-right decorative circle
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) {
                  final scale = 0.96 + (_pulseController.value * 0.08);
                  return Positioned(
                    top: -70.h,
                    right: -130.w,
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 340.r,
                        height: 340.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppColors().color35248F.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Animated bottom-left decorative circle
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) {
                  final scale = 1.04 - (_pulseController.value * 0.08);
                  return Positioned(
                    bottom: -60.h,
                    left: -80.w,
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 240.r,
                        height: 240.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppColors().color35248F.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    // Center pulsing glow + Zipo logo
                    _buildAnimatedLogo(),
                    SizedBox(height: 22.h),
                    // Brand title
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Text(
                          'XLIV GO',
                          style: TextStyle(
                            color: AppColors().colorWhite,
                            fontSize: 40.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    // Tagline
                    FadeTransition(
                      opacity: _taglineFade,
                      child: Text(
                        'Your ride, your way.',
                        style: TextStyle(
                          color: AppColors().colorB9A6FF,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    // Car driving in along a subtle road line
                    _buildDrivingCar(),
                    SizedBox(height: 36.h),
                    // Minimal animated progress bar
                    _buildProgressBar(),
                    SizedBox(height: 44.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _pulseController]),
      builder: (_, child) {
        final glowScale = 1.0 + (_pulseController.value * 0.28);
        final glowOpacity = (1.0 - _pulseController.value) * 0.35;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: glowScale * _logoScale.value,
              child: Container(
                width: 112.r,
                height: 112.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors().color6A47F5.withValues(alpha: glowOpacity),
                ),
              ),
            ),
            Opacity(
              opacity: _logoFade.value,
              child: Transform.scale(
                scale: _logoScale.value,
                child: child,
              ),
            ),
          ],
        );
      },
      child: Container(
        width: 88.r,
        height: 88.r,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors().color8C6BFF, AppColors().color6A47F5],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors().color6A47F5.withValues(alpha: 0.5),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'X',
          style: TextStyle(
            color: AppColors().colorWhite,
            fontSize: 52.sp,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildDrivingCar() {
    return SizedBox(
      width: double.infinity,
      height: 100.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 8.h,
            left: 32.w,
            right: 32.w,
            child: CustomPaint(
              size: Size(double.infinity, 4.h),
              painter: _SplashRoadPainter(color: AppColors().color7466C2),
            ),
          ),
          AnimatedBuilder(
            animation: _mainController,
            builder: (_, child) {
              return Opacity(
                opacity: _carFade.value,
                child: FractionalTranslation(
                  translation: Offset(_carProgress.value, 0),
                  child: child,
                ),
              );
            },
            child: SvgPicture.asset(
              'assets/svgs/car.svg',
              width: 150.w,
              height: 76.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 110.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Container(
          height: 4.h,
          color: AppColors().color2E2470,
          child: AnimatedBuilder(
            animation: _loaderProgress,
            builder: (_, __) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _loaderProgress.value,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    gradient: LinearGradient(
                      colors: [
                        AppColors().color6A47F5,
                        AppColors().colorB9A6FF
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SplashRoadPainter extends CustomPainter {
  final Color color;

  const _SplashRoadPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const dashWidth = 10.0;
    const dashSpace = 8.0;
    double x = 0;
    final y = size.height / 2;
    while (x < size.width) {
      final end = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _SplashRoadPainter oldDelegate) =>
      oldDelegate.color != color;
}
