import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/config/api_config.dart';
import '../models/auth_user.dart';
import '../models/employee.dart';
import 'api_exception.dart';
import 'api_logging_interceptor.dart';

/// REST client for the Laravel 13 Sanctum Employee Management API built with
/// [Dio].
///
/// Logs every request URL, headers, payload, response status/headers/body, and
/// errors in debug builds via [ApiLoggingInterceptor].
class EmployeeApiService {
  EmployeeApiService({
    required ApiConfig config,
    Dio? dio,
    String? initialToken,
    bool enableLogging = kDebugMode,
    void Function(String message)? logWriter,
    Duration timeout = const Duration(seconds: 15),
  })  : _config = config,
        _accessToken = initialToken?.trim(),
        _dio = dio ??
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
      ApiLoggingInterceptor(
        enabled: enableLogging,
        logWriter: logWriter,
      ),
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

  // ---------------------------------------------------------------------------
  // Public endpoints
  // ---------------------------------------------------------------------------

  /// Calls `GET /api/health` (public — no Bearer token required).
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/health',
        options: Options(headers: const {'Accept': 'application/json'}),
      );
      final json = _asJsonObject(response.data);
      return json?['status'] == 'ok';
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Calls `POST /api/auth/register` to create a new account.
  ///
  /// On success (`201 Created`), stores the returned token in memory and
  /// returns the full [AuthSession].
  Future<AuthSession> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'username': username.trim(),
          'email': email.trim(),
          'password': password,
          // 'password_confirmation': passwordConfirmation,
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
      final session = AuthSession.fromJson(json);
      setAccessToken(session.token);
      return session;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException {
      throw const ApiException(
        message: 'Unexpected registration response format from the server.',
      );
    }
  }

  /// Calls `POST /api/auth/login` with username and password.
  ///
  /// On success, saves the returned Sanctum token in memory and returns the
  /// full [AuthSession].
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/auth/login',
        data: {
          'username': username.trim(),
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
          message: 'Unexpected login response format from the server.',
        );
      }
      final session = AuthSession.fromJson(json);
      setAccessToken(session.token);
      return session;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException {
      throw const ApiException(
        message: 'Unexpected login response format from the server.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Auth endpoints (Bearer token required)
  // ---------------------------------------------------------------------------

  /// Calls `GET /api/auth/me` to validate the current token and fetch the
  /// authenticated user's profile.
  Future<AuthUser> getCurrentUser() async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/auth/me',
        options: _authOptions(),
      );
      final json = _asJsonObject(response.data);
      final data = json?['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          message: 'Unexpected profile payload returned by the server.',
        );
      }
      return AuthUser.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Calls `POST /api/auth/logout` to revoke the current Sanctum token and
  /// clears the in-memory copy.
  Future<void> logout() async {
    try {
      await _dio.post<dynamic>(
        '/api/auth/logout',
        options: _authOptions(),
      );
    } on DioException catch (e) {
      // Treat 401 on logout as already logged out.
      if (e.response?.statusCode != 401) {
        throw _mapDioException(e);
      }
    } finally {
      clearAccessToken();
    }
  }

  // ---------------------------------------------------------------------------
  // Employee CRUD endpoints (Bearer token required)
  // ---------------------------------------------------------------------------

  /// Calls `GET /api/employees` with optional pagination, search, and status
  /// filters.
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

  /// Calls `GET /api/employees/{id}`.
  Future<Employee> getEmployeeById(int id) async {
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

  /// Calls `POST /api/employees` and returns the created [Employee].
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

  /// Calls `PATCH /api/employees/{id}` with a partial JSON body and returns the
  /// complete updated [Employee] including recalculated derived fields.
  Future<Employee> updateEmployee(int id, Map<String, dynamic> patch) async {
    if (patch.isEmpty) {
      return getEmployeeById(id);
    }
    try {
      final response = await _dio.patch<dynamic>(
        '/api/employees/$id',
        data: patch,
        options: _authOptions(includeJsonContentType: true),
      );
      return _decodeEmployeeEnvelope(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Calls `DELETE /api/employees/{id}` expecting `204 No Content`.
  Future<void> deleteEmployee(int id) async {
    try {
      await _dio.delete<dynamic>(
        '/api/employees/$id',
        options: _authOptions(),
      );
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
    final data = json?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Unexpected employee payload returned by the server.',
      );
    }
    return Employee.fromJson(data);
  }

  ApiException _mapDioException(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode ?? 0;
      final json = _asJsonObject(error.response!.data);
      return ApiException.fromResponseBody(
        statusCode: statusCode,
        json: json,
      );
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const ApiException(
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
