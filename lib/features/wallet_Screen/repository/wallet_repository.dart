import 'package:zipo_user/features/wallet_Screen/model/wallet_response.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class WalletRepository {
  final WebAPIService _apiService;

  WalletRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<WalletResponse> getWallet({
    Function(AppError msg)? onError,
    Function(WalletResponse value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    return _apiService.executeAPI<WalletResponse>(
      methodToCall: _apiService.dio.get(urlWallet),
      converter: (data) => WalletResponse.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}
