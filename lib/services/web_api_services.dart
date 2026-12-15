import 'dart:async';

import 'package:zipo_user/models/app_error_model.dart';
import 'package:zipo_user/providers/_mixins.dart';
import 'package:zipo_user/utils/api_logger.dart';
import 'package:zipo_user/utils/extensions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '_mixins_api.dart';

class WebAPIService with WebAPIMixin, MixinAPIProvider {
  WebAPIService._initialise()
      : _dio = Dio(BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 20),
            headers: {
              "accept": "application/json",
              "Connection": "close",
            })) {
    dio.interceptors.add(_ConnectionRetryInterceptor(dio));
    if (kDebugMode) {
      dio.interceptors.add(_WebApiLoggerInterceptor());
    }
  }

  factory WebAPIService() => WebAPIService._initialise();

  final Dio _dio;

  Dio get dio => _dio;

  Future<bool> initTokenToHeader({bool initToken = true}) =>
      getTokenFromSharedPref().then((token) {
        if (token?.isEmpty ?? true) {
          return true;
        }
        if (_dio.options.headers.containsKey('Authorization')) {
          _dio.options.headers.remove('Authorization');
        }
        if (initToken) {
          final prefix = token!.contains('.') ? 'Bearer' : 'Token';
          _dio.options.headers
              .putIfAbsent('Authorization', () => '$prefix $token');
          debugPrint('Authorization==>$prefix $token');
        }
        return true;
      });

  ///initialize language code in header
  Future<bool> initLangPrefToHeader() =>
      getLanguageSharedPref().then((languageCode) async {
        if (_dio.options.headers.containsKey('lang')) {
          _dio.options.headers.remove('lang');
        }
        _dio.options.headers.putIfAbsent('lang', () => languageCode ?? 'en');
        return true;
      });

  /// Initializes the tenant code in the header.
  ///
  /// This function retrieves the tenant code from shared preferences and sets it
  /// in the Dio headers. If the 'tenant' header already exists, it is removed
  /// before setting the new tenant code.
  ///
  /// Returns a [Future] that completes with `true` when the tenant code is successfully set.
  Future<bool> initTenantPrefToHeader() =>
      getTenantCodeSharedPref().then((tenantCode) async {
        if (_dio.options.headers.containsKey('tenant')) {
          _dio.options.headers.remove('tenant');
        }
        _dio.options.headers.putIfAbsent('tenant', () => tenantCode ?? '0');
        return true;
      });

  /// Executes an API call and handles its response.
  ///
  /// This function performs the following steps:
  /// 1. Calls the provided API method.
  /// 2. Validates the response status and data.
  /// 3. Converts the response data using the provided converter function.
  /// 4. Calls the [onSuccess] callback if the response is successful.
  /// 5. Handles any errors using the [onDioError] function and calls the [onError] callback if provided.
  ///
  /// The function also supports refreshing the API call using the [functionToRefresh] parameter.
  ///
  /// - [methodToCall]: The API method to call, which returns a [Future] of [Response].
  /// - [converter]: A function to convert the response data.
  /// - [onError]: An optional callback for handling errors.
  /// - [onSuccess]: An optional callback for handling successful responses.
  /// - [functionToRefresh]: An optional function to refresh the API call.
  ///
  /// Returns a [Future] that completes with the converted response data.
  Future<T> executeAPI<T>({
    required Future<Response<dynamic>> methodToCall,
    required FutureOr<T> Function(
      Map<dynamic, dynamic> value,
    ) converter,
    Function(AppError msg)? onError,
    Function(T value)? onSuccess,
    Function? functionToRefresh,
  }) {
    return methodToCall
        .then(validateResStatusData)
        .then(converter)
        .then((value) {
      onSuccess?.call(value);
      return value;
    }).catchError((ex) {
      onDioError(ex, 'setRegistrationVerifyOTP',
          apiFunction: functionToRefresh);
      throw ex;
    }, test: (ex) => ex is DioException).handleAPIException(
      handleAPIException: handleAPIException,
      onShowError: (msg) {
        onError?.call(msg);
      },
    );
  }

  Future<T> executeListAPI<T>({
    required Future<Response<dynamic>> methodToCall,
    required FutureOr<T> Function(
      List<dynamic> value,
    ) converter,
    Function(AppError msg)? onError,
    Function(T value)? onSuccess,
    Function? functionToRefresh,
  }) {
    return methodToCall
        .then(validateResListData)
        .then(converter)
        .then((value) {
      onSuccess?.call(value);
      return value;
    }).catchError((ex) {
      onDioError(ex, 'executeListAPI', apiFunction: functionToRefresh);
      throw ex;
    }, test: (ex) => ex is DioException).handleAPIException(
      handleAPIException: handleAPIException,
      onShowError: (msg) {
        onError?.call(msg);
      },
    );
  }

  static String extractDioErrorMessage(DioException err) {
    final data = err.response?.data;
    if (data is Map) {
      for (final key in const ['message', 'Message', 'detail', 'error']) {
        final val = data[key];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString().trim();
        }
      }
      if (data.isNotEmpty) {
        final first = data.values.first;
        if (first is List && first.isNotEmpty) {
          return first.first.toString().trim();
        }
        if (first != null && first.toString().trim().isNotEmpty) {
          return first.toString().trim();
        }
      }
    }
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Please check your internet connection and try again.';
      default:
        return err.message ?? 'Something went wrong. Please try again.';
    }
  }
}

class _ConnectionRetryInterceptor extends Interceptor {
  final Dio _dio;

  _ConnectionRetryInterceptor(this._dio);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;
    final isTransientAbort =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown;

    if (!alreadyRetried && isTransientAbort) {
      err.requestOptions.extra['_retried'] = true;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      try {
        final response = await _dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (_) {}
    }
    handler.next(err);
  }
}

class _WebApiLoggerInterceptor extends Interceptor {
  static const _tag = 'WebAPIService';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    ApiLogger.request(
      tag: _tag,
      method: options.method,
      url: options.uri.toString(),
      body: options.data,
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    ApiLogger.response(
      tag: _tag,
      url: response.requestOptions.uri.toString(),
      data: response.data,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode?.toString() ?? err.type.name;
    ApiLogger.error(
      tag: _tag,
      url: err.requestOptions.uri.toString(),
      message: '$status: ${err.message ?? 'Unknown error'}',
      data: err.response?.data,
    );
    handler.next(err);
  }
}
