import 'package:dio/dio.dart';
import 'package:zipo_user/features/notifications_Screen/model/app_notification_item.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class NotificationsRepository {
  final WebAPIService _apiService;

  NotificationsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<AppNotificationItem>> getNotifications({
    Function(AppError msg)? onError,
    Function(List<AppNotificationItem> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlNotifications);
      final raw = response.data;
      List<dynamic> list = const [];
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final nested = raw['notifications'] ?? raw['results'] ?? raw['data'];
        if (nested is List) list = nested;
      }
      final items = list
          .whereType<Map>()
          .map((e) => AppNotificationItem.fromJson(e))
          .toList();
      onSuccess?.call(items);
      return items;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }
}
