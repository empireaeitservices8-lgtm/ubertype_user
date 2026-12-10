import 'package:zipo_user/config/app_config.dart';
import 'package:zipo_user/utils/enums.dart';

class UrlHelpers {
  static EnumBuildEnvironment get server => AppConfig.server;

  static String get baseURL {
    switch (server) {
      case EnumBuildEnvironment.live:
        return 'https://xlivgouser.pythonanywhere.com/api/';
      case EnumBuildEnvironment.uat:
        return 'https://xlivgouser.pythonanywhere.com/api/';
      case EnumBuildEnvironment.dg:
        return 'https://xlivgouser.pythonanywhere.com/api/';
    }
  }

  static String get key {
    switch (server) {
      case EnumBuildEnvironment.live:
        return '/// add key for live';
      case EnumBuildEnvironment.uat:
        return '/// add key for uat';
      case EnumBuildEnvironment.dg:
        return '/// add key for dg';
      }
  }

  static String get baseUrlApi {
    switch (server) {
      case EnumBuildEnvironment.live:
        return '/// add apiHead for live';
      case EnumBuildEnvironment.uat:
        return '/// add apiHead for uat';
      case EnumBuildEnvironment.dg:
        return '/// add apiHead for dg';
      }
  }
}
