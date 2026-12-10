import 'package:zipo_user/features/tripDetails_Screen/model/trip_details_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class TripDetailsRepository {
  final WebAPIService _apiService;

  TripDetailsRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<TripDetailsModel> getTripDetails({
    required int id,
    Function(AppError msg)? onError,
    Function(TripDetailsModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<TripDetailsModel>(
      methodToCall: _apiService.dio.get(urlRideDetails(id)),
      converter: (data) => TripDetailsModel.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
