import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/referral_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class ReferralRepository {
  final WebAPIService _apiService;

  ReferralRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<ReferralModel> getReferral({
    Function(AppError msg)? onError,
    Function(ReferralModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<ReferralModel>(
        methodToCall: _apiService.dio.get(urlAccountReferral),
        converter: (data) => ReferralModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }
}
