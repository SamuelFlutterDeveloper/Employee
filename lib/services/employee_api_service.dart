import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/config/api_config.dart';
import '../models/auth_user.dart';
import '../models/employee.dart';
import 'api_exception.dart';
import 'api_logging_interceptor.dart';

class EmployeeApiService {
  EmployeeApiService({
    required ApiConfig config,
    Dio? dio,
    String? initialToken,
    bool enableLogging = kDebugMode,
    void Function(String message)? logWriter,
    Duration timeout = const Duration(seconds: 15),
  }) : _config = config,
       _accessToken = initialToken?.trim(),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.normalizedBaseUrl,
               connectTimeout: timeout,
               receiveTimeout: timeout,
               sendTimeout: timeout,
               headers: const {'Accept': 'application/json'},
             ),
           ) {
    _dio.interceptors.add(
      ApiLoggingInterceptor(enabled: enableLogging, logWriter: logWriter),
    );
  }

  final ApiConfig _config;
  final Dio _dio;
  String? _accessToken;

  ApiConfig get config => _config;
  String? get accessToken => _accessToken;
  bool get hasToken => _accessToken != null && _accessToken!.isNotEmpty;

  void setAccessToken(String? token) {
    final trimmed = token?.trim();
    _accessToken = (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  void clearAccessToken() {
    _accessToken = null;
  }

  Future<RegisterResult> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/management/register',
        data: {
          'username': username.trim(),
          'email': email.trim(),
          'password': password,
        },
        options: Options(
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          contentType: Headers.jsonContentType,
        ),
      );
      final json = _asJsonObject(response.data);
      if (json == null) {
        throw const ApiException(
          message: 'Unexpected registration response format from the server.',
        );
      }
      return RegisterResult.fromJson(json);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException catch (e) {
      throw ApiException(message: e.message);
    }
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/management/login',
        data: {'username': username.trim(), 'password': password},
        options: Options(
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          contentType: Headers.jsonContentType,
        ),
      );
      final json = _asJsonObject(response.data);
      if (json == null) {
        throw const ApiException(
          message: 'Unexpected login response format from the server.',
        );
      }
      final session = AuthSession.fromJson(json);
      setAccessToken(session.token);
      return session;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException catch (e) {
      throw ApiException(message: e.message);
    }
  }

  Future<AuthUser> getCurrentUser() async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/management/profile',
        options: _authOptions(),
      );
      final json = _asJsonObject(response.data);
      final raw = json?['management'] ?? json?['data'];
      if (raw is Map) {
        return AuthUser.fromJson(
          raw.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
      throw const ApiException(
        message: 'Unexpected profile payload returned by the server.',
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<void> logout() async {
    clearAccessToken();
  }

  Future<EmployeeListResponse> getEmployees({
    int page = 1,
    int pageSize = 20,
    String? query,
    EmployeeStatus? status,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'page_size': pageSize.clamp(1, 100),
    };
    final trimmedQuery = query?.trim() ?? '';
    if (trimmedQuery.isNotEmpty) {
      params['q'] = trimmedQuery;
    }
    if (status != null) {
      params['status'] = status.apiValue;
    }

    try {
      final response = await _dio.get<dynamic>(
        '/api/employees',
        queryParameters: params,
        options: _authOptions(),
      );
      final json = _asJsonObject(response.data);
      if (json == null) {
        throw const ApiException(
          message: 'Unexpected response format from the server.',
        );
      }
      return EmployeeListResponse.fromJson(json);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Employee> getEmployeeById(String id) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/employees/$id',
        options: _authOptions(),
      );
      return _decodeEmployeeEnvelope(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Employee> createEmployee(EmployeePayload payload) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/employees',
        data: payload.toCreateJson(),
        options: _authOptions(includeJsonContentType: true),
      );
      return _decodeEmployeeEnvelope(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Employee> updateEmployee(String id, EmployeePayload payload) async {
    try {
      final response = await _dio.put<dynamic>(
        '/api/employees/$id',
        data: payload.toUpdateJson(),
        options: _authOptions(includeJsonContentType: true),
      );
      return _decodeEmployeeEnvelope(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _dio.delete<dynamic>('/api/employees/$id', options: _authOptions());
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  void dispose() {
    _dio.close();
  }

  Options _authOptions({bool includeJsonContentType = false}) {
    final headers = <String, dynamic>{
      'Accept': 'application/json',
      if (hasToken) 'Authorization': 'Bearer $_accessToken',
      if (includeJsonContentType) 'Content-Type': 'application/json',
    };
    return Options(
      headers: headers,
      contentType: includeJsonContentType ? Headers.jsonContentType : null,
    );
  }

  Employee _decodeEmployeeEnvelope(dynamic body) {
    final json = _asJsonObject(body);
    final raw = json?['employee'] ?? json?['data'];
    if (raw is Map) {
      return Employee.fromJson(
        raw.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    if (json != null && (json.containsKey('id') || json.containsKey('_id'))) {
      return Employee.fromJson(json);
    }
    throw const ApiException(
      message: 'Unexpected employee payload returned by the server.',
    );
  }

  ApiException _mapDioException(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode ?? 0;
      final json = _asJsonObject(error.response!.data);
      return ApiException.fromResponseBody(statusCode: statusCode, json: json);
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiException(
        message: 'The server took too long to respond. Please try again.',
      ),
      DioExceptionType.connectionError => const ApiException(
        message:
            'Could not reach the server. Check your internet connection and API base URL.',
      ),
      DioExceptionType.cancel => const ApiException(
        message: 'The request was cancelled.',
      ),
      _ => ApiException(
        message: error.message?.trim().isNotEmpty == true
            ? error.message!.trim()
            : 'Network request failed. Please try again.',
      ),
    };
  }

  Map<String, dynamic>? _asJsonObject(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } on FormatException {
        return null;
      }
    }
    return null;
  }
}
