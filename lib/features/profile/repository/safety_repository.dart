import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/trusted_contact_item.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class SafetyRepository {
  final WebAPIService _apiService;

  SafetyRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<TrustedContactsData> getContacts({
    Function(AppError msg)? onError,
    Function(TrustedContactsData value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlSafetyContacts);
      final raw = response.data;
      List<TrustedContactItem> contacts = const [];
      bool? autoShare;

      if (raw is List) {
        contacts = raw
            .whereType<Map>()
            .map((e) => TrustedContactItem.fromJson(e))
            .toList();
      } else if (raw is Map) {
        final listRaw = raw['contacts'] ?? raw['results'] ?? raw['data'];
        if (listRaw is List) {
          contacts = listRaw
              .whereType<Map>()
              .map((e) => TrustedContactItem.fromJson(e))
              .toList();
        }
        if (raw.containsKey('auto_share_trips')) {
          autoShare = raw['auto_share_trips'] == true ||
              raw['auto_share_trips']?.toString().toLowerCase() == 'true';
        }
      }

      final result = TrustedContactsData(
        contacts: contacts,
        autoShareTrips: autoShare,
      );
      onSuccess?.call(result);
      return result;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<TrustedContactItem> createContact({
    required String name,
    required String phoneNumber,
    required String relationship,
    Function(AppError msg)? onError,
    Function(TrustedContactItem value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<TrustedContactItem>(
        methodToCall: _apiService.dio.post(
          urlSafetyContacts,
          data: {
            'name': name,
            'phone_number': phoneNumber,
            'relationship': relationship,
          },
        ),
        converter: (data) => TrustedContactItem.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<void> deleteContact({
    required int id,
    Function(AppError msg)? onError,
    VoidCallback? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      await _apiService.dio.delete(urlSafetyContactDelete(id));
      onSuccess?.call();
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<bool> updateAutoShare({
    required bool enabled,
    Function(AppError msg)? onError,
    Function(bool value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.patch(
        urlSafetyAutoShare,
        data: {
          'auto_share_trips': enabled,
        },
      );
      bool updated = enabled;
      if (response.data is Map && response.data['auto_share_trips'] != null) {
        final rawVal = response.data['auto_share_trips'];
        updated = rawVal == true || rawVal.toString().toLowerCase() == 'true';
      }
      onSuccess?.call(updated);
      return updated;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<String> triggerSos({
    Function(AppError msg)? onError,
    Function(String message)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(urlSafetySos);
      String msg = 'Emergency SOS alert sent to your trusted contacts.';
      if (response.data is Map && response.data['message'] != null) {
        final serverMsg = response.data['message'].toString().trim();
        if (serverMsg.isNotEmpty) msg = serverMsg;
      }
      onSuccess?.call(msg);
      return msg;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }
}

typedef VoidCallback = void Function();
