import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Dio interceptor that logs every API request URL, headers, payload,
/// response status/headers/body, and errors in debug builds.
///
/// Note: Debug logs include the raw request payload and `Authorization` header
/// for local troubleshooting. Do not share screenshots of console logs
/// containing real passwords or tokens.
class ApiLoggingInterceptor extends Interceptor {
  ApiLoggingInterceptor({
    this.enabled = kDebugMode,
    void Function(String message)? logWriter,
  }) : _logWriter = logWriter ?? _defaultLogWriter;

  final bool enabled;
  final void Function(String message) _logWriter;

  static const JsonEncoder _prettyJson = JsonEncoder.withIndent('  ');

  static void _defaultLogWriter(String message) {
    debugPrint(message, wrapWidth: 1024);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      final buffer = StringBuffer()
        ..writeln('╔══════════════════ API REQUEST ══════════════════')
        ..writeln('║ Method  : ${options.method}')
        ..writeln('║ URL     : ${options.uri}')
        ..writeln('║ Headers : ${_formatData(options.headers)}');
      if (options.queryParameters.isNotEmpty) {
        buffer.writeln('║ Query   : ${_formatData(options.queryParameters)}');
      }
      if (options.data != null) {
        buffer.writeln('║ Payload : ${_formatData(options.data)}');
      }
      buffer.write('╚═════════════════════════════════════════════════');
      _logWriter(buffer.toString());
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      final buffer = StringBuffer()
        ..writeln('╔══════════════════ API RESPONSE ═════════════════')
        ..writeln('║ Method  : ${response.requestOptions.method}')
        ..writeln('║ URL     : ${response.realUri}')
        ..writeln('║ Status  : ${response.statusCode} ${response.statusMessage ?? ''}'.trimRight())
        ..writeln('║ Headers : ${_formatData(response.headers.map)}')
        ..writeln('║ Body    : ${_formatData(response.data)}')
        ..write('╚═════════════════════════════════════════════════');
      _logWriter(buffer.toString());
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      final buffer = StringBuffer()
        ..writeln('╔══════════════════ API ERROR ════════════════════')
        ..writeln('║ Method  : ${err.requestOptions.method}')
        ..writeln('║ URL     : ${err.requestOptions.uri}')
        ..writeln('║ Type    : ${err.type.name}')
        ..writeln('║ Status  : ${err.response?.statusCode ?? 'N/A'}')
        ..writeln('║ Message : ${err.message ?? err.error}');
      if (err.requestOptions.data != null) {
        buffer.writeln('║ Payload : ${_formatData(err.requestOptions.data)}');
      }
      if (err.response != null) {
        buffer
          ..writeln('║ Headers : ${_formatData(err.response!.headers.map)}')
          ..writeln('║ Body    : ${_formatData(err.response!.data)}');
      }
      buffer.write('╚═════════════════════════════════════════════════');
      _logWriter(buffer.toString());
    }
    handler.next(err);
  }

  String _formatData(dynamic data) {
    if (data == null) return 'null';
    if (data is String) {
      if (data.trim().isEmpty) return '<empty>';
      try {
        final decoded = jsonDecode(data);
        return _prettyJson.convert(decoded);
      } on FormatException {
        return data;
      }
    }
    try {
      return _prettyJson.convert(data);
    } on JsonUnsupportedObjectError {
      return data.toString();
    }
  }
}
