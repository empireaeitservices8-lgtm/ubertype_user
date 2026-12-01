import 'package:flutter/material.dart';
import 'package:zipo_user/utils/enums.dart';

class AppConfig {
  static const appName = "zipo_user";
  static const bundleId = "com.zipo.user";
  static const designWidth = 393.0;
  static const designHeight = 852.0;

  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
  GlobalKey bottomNavigationKey = GlobalKey();
  static bool isDebugMode = true;

  static EnumBuildEnvironment server = EnumBuildEnvironment.dg;
}
