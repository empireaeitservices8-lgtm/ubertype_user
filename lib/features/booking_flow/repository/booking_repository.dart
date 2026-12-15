import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:zipo_user/features/booking_flow/model/booking_models.dart';
import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/services/web_api_services.dart';
import 'package:zipo_user/utils/urls.dart';

class BookingRepository {
  final WebAPIService _apiService;

  BookingRepository({WebAPIService? apiService})
      : _apiService = apiService ?? WebAPIService();

  Future<List<DestinationPlace>> searchPlaces({
    String query = '',
    Function(AppError msg)? onError,
    Function(List<DestinationPlace> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(
        urlPlacesSearch,
        queryParameters: query.trim().isNotEmpty ? {'q': query.trim()} : null,
      );
      var raw = response.data;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {}
      }
      List<dynamic> list = const [];
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final nested = raw['places'] ?? raw['results'] ?? raw['data'];
        if (nested is List) list = nested;
      }
      final places = list
          .whereType<Map>()
          .map((e) => DestinationPlace.fromJson(e))
          .toList();
      onSuccess?.call(places);
      return places;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<NearbyDriversResponse> getNearbyDriversResponse({
    String? lat,
    String? lng,
    Function(AppError msg)? onError,
    Function(NearbyDriversResponse value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final params = <String, dynamic>{};
      if (lat != null && lat.isNotEmpty) params['lat'] = lat;
      if (lng != null && lng.isNotEmpty) params['lng'] = lng;

      final response = await _apiService.dio.get(
        urlDriversNearby,
        queryParameters: params.isNotEmpty ? params : null,
      );
      var raw = response.data;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {}
      }
      final parsed = NearbyDriversResponse.fromDynamic(raw);
      onSuccess?.call(parsed);
      return parsed;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<List<NearbyDriverModel>> getNearbyDrivers({
    String? lat,
    String? lng,
    Function(AppError msg)? onError,
    Function(List<NearbyDriverModel> value)? onSuccess,
  }) async {
    final res = await getNearbyDriversResponse(
      lat: lat,
      lng: lng,
      onError: onError,
    );
    onSuccess?.call(res.drivers);
    return res.drivers;
  }

  Future<List<RideOption>> estimateRides({
    required String pickupLat,
    required String pickupLng,
    required String dropoffLat,
    required String dropoffLng,
    String? promoCode,
    Function(AppError msg)? onError,
    Function(List<RideOption> value)? onSuccess,
    void Function(String distanceKm, int durationMin)? onSummary,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final payload = <String, dynamic>{
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        if (promoCode != null && promoCode.trim().isNotEmpty)
          'promo_code': promoCode.trim(),
      };
      final response = await _apiService.dio.post(
        urlRidesEstimate,
        data: payload,
      );
      var raw = response.data;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {}
      }
      List<dynamic> list = const [];
      if (raw is Map) {
        final dist = raw['distance_km']?.toString() ?? '';
        final durRaw = raw['duration_min'];
        final dur = durRaw is num ? durRaw.toInt() : int.tryParse('$durRaw') ?? 0;
        onSummary?.call(dist, dur);
      }
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final nested = raw['estimates'] ??
            raw['categories'] ??
            raw['options'] ??
            raw['rides'] ??
            raw['results'];
        if (nested is List) list = nested;
      }
      final options = list
          .whereType<Map>()
          .map((e) => RideOption.fromJson(e))
          .toList();
      onSuccess?.call(options);
      return options;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<BookedRideModel> bookRide({
    required int vehicleCategoryId,
    required String pickupAddress,
    required String pickupLat,
    required String pickupLng,
    required String dropoffAddress,
    required String dropoffLat,
    required String dropoffLng,
    String? promoCode,
    required String paymentMethodType,
    Function(AppError msg)? onError,
    Function(BookedRideModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final payload = <String, dynamic>{
        'vehicle_category_id': vehicleCategoryId,
        'pickup_address': pickupAddress,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'dropoff_address': dropoffAddress,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        if (promoCode != null && promoCode.trim().isNotEmpty)
          'promo_code': promoCode.trim(),
        'payment_method_type': paymentMethodType.toLowerCase(),
      };
      return await _apiService.executeAPI<BookedRideModel>(
        methodToCall: _apiService.dio.post(urlRides, data: payload),
        converter: (data) => BookedRideModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<BookedRideModel> getRideStatus({
    required int rideId,
    Function(AppError msg)? onError,
    Function(BookedRideModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<BookedRideModel>(
        methodToCall: _apiService.dio.get(urlRideDetails(rideId)),
        converter: (data) => BookedRideModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<String> cancelRide({
    required int rideId,
    required String reason,
    Function(AppError msg)? onError,
    Function(String message)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(
        urlRideCancel(rideId),
        data: {'reason': reason},
      );
      String msg = 'Ride cancelled';
      if (response.data is Map && response.data['message'] != null) {
        final s = response.data['message'].toString().trim();
        if (s.isNotEmpty) msg = s;
      }
      onSuccess?.call(msg);
      return msg;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<List<ChatMessage>> getRideMessages({
    required int rideId,
    Function(AppError msg)? onError,
    Function(List<ChatMessage> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.get(urlRideMessages(rideId));
      var raw = response.data;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {}
      }
      List<dynamic> list = const [];
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final nested = raw['messages'] ?? raw['results'] ?? raw['data'];
        if (nested is List) list = nested;
      }
      final messages = list
          .whereType<Map>()
          .map((e) => ChatMessage.fromJson(e))
          .toList();
      onSuccess?.call(messages);
      return messages;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<ChatMessage> sendRideMessage({
    required int rideId,
    required String message,
    Function(AppError msg)? onError,
    Function(ChatMessage value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(
        urlRideMessages(rideId),
        data: {'message': message},
      );
      var raw = response.data;
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {}
      }
      final sent = raw is Map
          ? ChatMessage.fromJson(raw)
          : ChatMessage(text: message, isMe: true, isSeen: true);
      onSuccess?.call(sent);
      return sent;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<String> submitTip({
    required int rideId,
    required String tipAmount,
    required String comment,
    Function(AppError msg)? onError,
    Function(String message)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(
        urlRideTip(rideId),
        data: {
          'tip_amount': tipAmount,
          'comment': comment,
        },
      );
      String msg = 'Tip added successfully';
      if (response.data is Map && response.data['message'] != null) {
        final s = response.data['message'].toString().trim();
        if (s.isNotEmpty) msg = s;
      }
      onSuccess?.call(msg);
      return msg;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<RideReceiptModel> getReceipt({
    required int rideId,
    Function(AppError msg)? onError,
    Function(RideReceiptModel value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<RideReceiptModel>(
        methodToCall: _apiService.dio.get(urlRideReceipt(rideId)),
        converter: (data) => RideReceiptModel.fromJson(data),
        onSuccess: onSuccess,
        onError: onError,
      );
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<String> submitRating({
    required int rideId,
    required int rating,
    required String feedback,
    Function(AppError msg)? onError,
    Function(String message)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      final response = await _apiService.dio.post(
        urlRideRate(rideId),
        data: {
          'rating': rating,
          'feedback': feedback,
        },
      );
      String msg = 'Thanks for your feedback!';
      if (response.data is Map && response.data['message'] != null) {
        final s = response.data['message'].toString().trim();
        if (s.isNotEmpty) msg = s;
      }
      onSuccess?.call(msg);
      return msg;
    } on DioException catch (ex) {
      final msg = WebAPIService.extractDioErrorMessage(ex);
      onError?.call(AppError(message: msg));
      rethrow;
    }
  }

  Future<Map<dynamic, dynamic>> addPaymentMethod({
    required String methodType,
    required String brand,
    required String last4,
    required int expiryMonth,
    required int expiryYear,
    required String cardHolderName,
    required bool isDefault,
    Function(AppError msg)? onError,
    Function(Map<dynamic, dynamic> value)? onSuccess,
  }) async {
    await _apiService.initTokenToHeader();
    try {
      return await _apiService.executeAPI<Map<dynamic, dynamic>>(
        methodToCall: _apiService.dio.post(
          urlPaymentMethods,
          data: {
            'method_type': methodType,
            'brand': brand,
            'last4': last4,
            'expiry_month': expiryMonth,
            'expiry_year': expiryYear,
            'card_holder_name': cardHolderName,
            'is_default': isDefault,
          },
        ),
        converter: (data) => data,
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
