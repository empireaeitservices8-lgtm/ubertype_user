import 'package:dio/dio.dart';
import 'package:zipo_user/features/profile/model/help_ticket_model.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class HelpRepository {
  final WebAPIService _apiService;

  HelpRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<Map<dynamic, dynamic>> getHelpCenter({
    Function(AppError msg)? onError,
    Function(Map<dynamic, dynamic> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlHelp);
      final raw = response.data;
      final Map<dynamic, dynamic> map = raw is Map
          ? raw
          : raw is List
              ? {'topics': raw}
              : <dynamic, dynamic>{};
      onSuccess?.call(map);
      return map;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<List<HelpTicketModel>> getTickets({
    Function(AppError msg)? onError,
    Function(List<HelpTicketModel> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlHelpTickets);
      final raw = response.data;
      List<dynamic> list = const [];
      if (raw is List) {
        list = raw;
      } else if (raw is Map && raw['results'] is List) {
        list = raw['results'] as List;
      } else if (raw is Map && raw['tickets'] is List) {
        list = raw['tickets'] as List;
      }
      final tickets = list
          .whereType<Map>()
          .map((item) => HelpTicketModel.fromJson(item))
          .toList();
      onSuccess?.call(tickets);
      return tickets;
    } on DioException catch (ex) {
      final msg = _extractErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<HelpTicketModel> createTicket({
    required String subject,
    required String message,
    int? rideId,
    Function(AppError msg)? onError,
    Function(HelpTicketModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    final payload = <String, dynamic>{
      'subject': subject,
      'message': message,
      if (rideId != null) 'ride': rideId,
    };
    return _apiService.executeAPI<HelpTicketModel>(
      methodToCall: _apiService.dio.post(
        urlHelpTickets,
        data: payload,
      ),
      converter: (data) => HelpTicketModel.fromJson(data),
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  String _extractErrorMessage(DioException err) {
    final data = err.response?.data;
    if (data is Map) {
      for (final key in const ['message', 'detail', 'error']) {
        if (data[key] != null && data[key].toString().trim().isNotEmpty) {
          return data[key].toString();
        }
      }
      if (data.isNotEmpty) {
        final first = data.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first != null) return first.toString();
      }
    }
    return err.message ?? 'Something went wrong. Please try again.';
  }
}
