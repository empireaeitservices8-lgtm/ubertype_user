import 'package:flutter/material.dart';
import 'package:zipo_user/utils/enums.dart';

class AppConfig {
  static const appName = "XLIV GO user";
  static const bundleId = "com.xlivgo.user";
  static const designWidth = 393.0;
  static const designHeight = 852.0;

  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
  GlobalKey bottomNavigationKey = GlobalKey();
  static bool isDebugMode = true;

  static EnumBuildEnvironment server = EnumBuildEnvironment.dg;
}
