import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/zipo_one_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class ZipoOneRepository {
  final WebAPIService _apiService;

  ZipoOneRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<ZipoOneMembershipModel> getMembership({
    Function(AppError msg)? onError,
    Function(ZipoOneMembershipModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<ZipoOneMembershipModel>(
        methodToCall: _apiService.dio.get(urlZipoOne),
        converter: (data) => ZipoOneMembershipModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<ZipoOneMembershipModel> joinMembership({
    required String plan,
    Function(AppError msg)? onError,
    Function(ZipoOneMembershipModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<ZipoOneMembershipModel>(
        methodToCall: _apiService.dio.post(
          urlZipoOneJoin,
          data: {'plan': plan},
        ),
        converter: (data) => ZipoOneMembershipModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<ZipoOneMembershipModel> cancelMembership({
    Function(AppError msg)? onError,
    Function(ZipoOneMembershipModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<ZipoOneMembershipModel>(
        methodToCall: _apiService.dio.post(urlZipoOneCancel),
        converter: (data) => ZipoOneMembershipModel.fromJson(data),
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
