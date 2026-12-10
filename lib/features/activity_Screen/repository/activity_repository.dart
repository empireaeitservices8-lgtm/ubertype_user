import 'package:zipo_user/features/activity_Screen/model/activity_trip_item.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class ActivityRepository {
  final WebAPIService _apiService;

  ActivityRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<ActivityTripItem>> getRides({
    required String tab,
    Function(AppError msg)? onError,
    Function(List<ActivityTripItem> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeListAPI<List<ActivityTripItem>>(
      methodToCall: _apiService.dio.get(
        urlRides,
        queryParameters: {'tab': tab},
      ),
      converter: (list) => list
          .whereType<Map>()
          .map((item) => ActivityTripItem.fromJson(item))
          .toList(),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
