import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/saved_place_item.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class SavedPlacesRepository {
  final WebAPIService _apiService;

  SavedPlacesRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<SavedPlacesData> getSavedPlaces({
    Function(AppError msg)? onError,
    Function(SavedPlacesData value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlSavedPlaces);
      final raw = response.data;
      List<SavedPlaceItem> saved = const [];
      List<SavedPlaceItem> recent = const [];

      if (raw is List) {
        saved = raw
            .whereType<Map>()
            .map((e) => SavedPlaceItem.fromJson(e))
            .toList();
      } else if (raw is Map) {
        final savedRaw = raw['saved_places'] ?? raw['places'] ?? raw['results'];
        if (savedRaw is List) {
          saved = savedRaw
              .whereType<Map>()
              .map((e) => SavedPlaceItem.fromJson(e))
              .toList();
        }
        final recentRaw = raw['recent_places'] ?? raw['recent'];
        if (recentRaw is List) {
          recent = recentRaw
              .whereType<Map>()
              .map((e) => SavedPlaceItem.fromJson(e, isRecent: true))
              .toList();
        }
      }

      final result = SavedPlacesData(
        savedPlaces: saved,
        recentPlaces: recent,
      );
      onSuccess?.call(result);
      return result;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<SavedPlaceItem> addSavedPlace({
    required String label,
    required String address,
    Function(AppError msg)? onError,
    Function(SavedPlaceItem value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(
        urlSavedPlaces,
        data: {
          'label': label,
          'address': address,
        },
      );
      final raw = response.data;
      final item = raw is Map
          ? SavedPlaceItem.fromJson(raw)
          : SavedPlaceItem(
              label: label,
              address: address,
              icon: SavedPlaceItem.fromJson({'label': label}).icon,
            );
      onSuccess?.call(item);
      return item;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }
}
