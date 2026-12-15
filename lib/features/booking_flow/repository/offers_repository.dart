import 'package:dio/dio.dart';
import 'package:zipo_user/features/booking_flow/model/offer_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class OffersRepository {
  final WebAPIService _apiService;

  OffersRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<PromoOfferItem>> getOffers({
    Function(AppError msg)? onError,
    Function(List<PromoOfferItem> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlOffers);
      final raw = response.data;
      List<dynamic> list = const [];
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final nested = raw['offers'] ?? raw['results'] ?? raw['data'];
        if (nested is List) list = nested;
      }

      final offers = <PromoOfferItem>[];
      for (int i = 0; i < list.length; i++) {
        final item = list[i];
        if (item is Map) {
          offers.add(PromoOfferItem.fromJson(item, index: i));
        }
      }
      onSuccess?.call(offers);
      return offers;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<ValidateOfferResponse> validateOffer({
    required String code,
    required String fare,
    Function(AppError msg)? onError,
    Function(ValidateOfferResponse value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<ValidateOfferResponse>(
        methodToCall: _apiService.dio.post(
          urlOffersValidate,
          data: {
            'code': code,
            'fare': fare,
          },
        ),
        converter: (data) => ValidateOfferResponse.fromJson(data),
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
