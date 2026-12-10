import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

class ApiLogger {
  static const _prettyJson = JsonEncoder.withIndent('  ');

  static String _prettyEncode(dynamic data) {
    if (data == null) return 'null';
    try {
      if (data is Map || data is List) {
        return _prettyJson.convert(data);
      }
      if (data is String && data.trim().isNotEmpty) {
        return _prettyJson.convert(jsonDecode(data));
      }
    } catch (_) {}
    return data.toString();
  }

  static void _emit(String tag, String header, [String? body]) {
    final full = body != null ? '$header\n$body' : header;
    log(full, name: tag);
    debugPrint('[$tag] $full');
  }

  static void request({
    required String tag,
    required String method,
    required String url,
    dynamic body,
  }) {
    _emit(
      tag,
      'REQUEST => $method $url',
      body != null ? _prettyEncode(body) : null,
    );
  }

  static void response({
    required String tag,
    required String url,
    dynamic data,
  }) {
    _emit(
      tag,
      'RESPONSE => $url',
      _prettyEncode(data),
    );
  }

  static void error({
    required String tag,
    required String url,
    required String message,
    dynamic data,
  }) {
    final details = data != null ? '$message\n${_prettyEncode(data)}' : message;
    _emit(
      tag,
      'ERROR => $url',
      details,
    );
  }
}
