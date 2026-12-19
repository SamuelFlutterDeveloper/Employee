import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employee_project/core/config/api_config.dart';
import 'package:employee_project/models/employee.dart';
import 'package:employee_project/services/api_exception.dart';
import 'package:employee_project/services/employee_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }
}

ResponseBody _jsonResponse(Object? body, int statusCode) {
  return ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Dio _buildDio(
  ApiConfig config,
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.normalizedBaseUrl,
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.httpClientAdapter = _StubAdapter(handler);
  return dio;
}

void main() {
  const testConfig = ApiConfig(baseUrl: 'http://localhost:8000');

  test('register sends confirmation field, stores token, and logs payload',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/auth/register');
      expect(options.data, {
        'name': 'Ava Patel',
        'username': 'ava-patel',
        'email': 'ava@example.com',
        'password': 'super-secret-password',
        'password_confirmation': 'super-secret-password',
      });
      return _jsonResponse({
        'data': {
          'token': '2|register-token',
          'user': {
            'id': 2,
            'name': 'Ava Patel',
            'username': 'ava-patel',
            'email': 'ava@example.com',
          },
        },
      }, 201);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      enableLogging: true,
      logWriter: logs.add,
    );

    final session = await service.register(
      name: ' Ava Patel ',
      username: ' ava-patel ',
      email: ' ava@example.com ',
      password: 'super-secret-password',
      passwordConfirmation: 'super-secret-password',
    );

    expect(session.token, '2|register-token');
    expect(session.user.username, 'ava-patel');
    expect(service.accessToken, '2|register-token');
    expect(
      logs.any((l) => l.contains('"password": "super-secret-password"')),
      isTrue,
    );
    expect(
      logs.any(
        (l) => l.contains('"password_confirmation": "super-secret-password"'),
      ),
      isTrue,
    );
  });

  test('login stores token, returns session, and logs payload',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/auth/login');
      expect(options.data, {
        'username': 'directory-admin',
        'password': 'super-secret-password',
      });
      return _jsonResponse({
        'data': {
          'token': '1|sanctum-token',
          'user': {
            'id': 1,
            'name': 'Directory Admin',
            'username': 'directory-admin',
            'email': 'admin@example.com',
          },
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      enableLogging: true,
      logWriter: logs.add,
    );

    final session = await service.login(
      username: 'directory-admin',
      password: 'super-secret-password',
    );
    expect(session.token, '1|sanctum-token');
    expect(service.accessToken, '1|sanctum-token');
    expect(
      logs.any((l) => l.contains('"password": "super-secret-password"')),
      isTrue,
    );
  });

  test('getCurrentUser calls /api/auth/me with Bearer token', () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'GET');
      expect(options.path, '/api/auth/me');
      expect(options.headers['Authorization'], 'Bearer 1|sanctum-token');
      return _jsonResponse({
        'data': {
          'id': 1,
          'name': 'Directory Admin',
          'username': 'directory-admin',
          'email': 'admin@example.com',
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: '1|sanctum-token',
      enableLogging: false,
    );
    final user = await service.getCurrentUser();
    expect(user.username, 'directory-admin');
  });

  test('logout calls POST /api/auth/logout and clears token', () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/auth/logout');
      expect(options.headers['Authorization'], 'Bearer 1|sanctum-token');
      return _jsonResponse({'message': 'Logged out successfully.'}, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: '1|sanctum-token',
      enableLogging: false,
    );
    await service.logout();
    expect(service.hasToken, isFalse);
  });

  test('checkHealth calls public /api/health without Authorization header',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'GET');
      expect(options.path, '/api/health');
      expect(options.headers.containsKey('Authorization'), isFalse);
      return _jsonResponse({'status': 'ok'}, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      enableLogging: true,
      logWriter: logs.add,
    );

    expect(await service.checkHealth(), isTrue);
    expect(
      logs.any((l) => l.contains('API REQUEST') && l.contains('/api/health')),
      isTrue,
    );
    expect(
      logs.any((l) => l.contains('API RESPONSE') && l.contains('"status": "ok"')),
      isTrue,
    );
  });

  test('getEmployees sends Bearer token, query params, and logs full details',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'GET');
      expect(options.headers['Authorization'], 'Bearer test-token-123');
      expect(options.queryParameters, {
        'page': 1,
        'page_size': 10,
        'q': 'engineer',
        'status': 'active',
      });
      return _jsonResponse({
        'data': [
          {
            'id': 1,
            'name': 'Ava Patel',
            'email': 'ava.patel@example.com',
            'position': 'Engineering Manager',
            'department': 'Engineering',
            'employment_date': '2018-03-12',
            'status': 'active',
            'years_of_service': 8,
            'highlight_eligible': true,
          },
        ],
        'meta': {
          'page': 1,
          'page_size': 10,
          'total': 1,
          'total_pages': 1,
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'test-token-123',
      enableLogging: true,
      logWriter: logs.add,
    );
    final result = await service.getEmployees(
      page: 1,
      pageSize: 10,
      query: 'engineer',
      status: EmployeeStatus.active,
    );

    expect(result.employees, hasLength(1));
    expect(result.employees.first.highlightEligible, isTrue);
    expect(result.meta.total, 1);
    expect(logs.any((l) => l.contains('Bearer test-token-123')), isTrue);
    expect(logs.any((l) => l.contains('Ava Patel')), isTrue);
  });

  test('createEmployee posts JSON without derived fields and logs payload',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.headers['Authorization'], 'Bearer test-token-123');
      final body = options.data as Map<String, dynamic>;
      expect(body.containsKey('years_of_service'), isFalse);
      expect(body.containsKey('highlight_eligible'), isFalse);
      expect(body['name'], 'Sam Lee');

      return _jsonResponse({
        'data': {
          'id': 5,
          'name': 'Sam Lee',
          'email': 'sam.lee@example.com',
          'position': 'Engineer',
          'department': 'Engineering',
          'employment_date': '2020-01-10',
          'status': 'active',
          'years_of_service': 6,
          'highlight_eligible': true,
        },
      }, 201);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'test-token-123',
      enableLogging: true,
      logWriter: logs.add,
    );
    final created = await service.createEmployee(
      const EmployeePayload(
        name: 'Sam Lee',
        email: 'sam.lee@example.com',
        position: 'Engineer',
        department: 'Engineering',
        employmentDate: '2020-01-10',
        status: EmployeeStatus.active,
      ),
    );
    expect(created.id, 5);
    expect(created.highlightEligible, isTrue);
    expect(
      logs.any((l) => l.contains('Payload') && l.contains('Sam Lee')),
      isTrue,
    );
  });

  test('updateEmployee sends PATCH and parses updated derived fields',
      () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'PATCH');
      expect(options.path, '/api/employees/5');
      expect(options.data, {'status': 'inactive'});
      return _jsonResponse({
        'data': {
          'id': 5,
          'name': 'Sam Lee',
          'email': 'sam.lee@example.com',
          'position': 'Engineer',
          'department': 'Engineering',
          'employment_date': '2020-01-10',
          'status': 'inactive',
          'years_of_service': 6,
          'highlight_eligible': false,
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'test-token-123',
      enableLogging: false,
    );
    final updated = await service.updateEmployee(5, {'status': 'inactive'});
    expect(updated.status, EmployeeStatus.inactive);
    expect(updated.highlightEligible, isFalse);
  });

  test('deleteEmployee accepts 204 No Content', () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'DELETE');
      expect(options.path, '/api/employees/5');
      return ResponseBody.fromString('', 204);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'test-token-123',
      enableLogging: false,
    );
    await expectLater(service.deleteEmployee(5), completes);
  });

  test('parses 422 validation errors and 429 rate limits', () async {
    final dio = _buildDio(testConfig, (options) async {
      if (options.path == '/api/auth/login') {
        return _jsonResponse({
          'error': {
            'message': 'Too many login attempts.',
            'details': null,
          },
        }, 429);
      }
      return _jsonResponse({
        'error': {
          'message': 'The employee data is invalid.',
          'details': {
            'email': 'The email field must be a valid email address.',
          },
        },
      }, 422);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'test-token-123',
      enableLogging: false,
    );

    await expectLater(
      service.login(username: 'directory-admin', password: 'wrong'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isRateLimited, 'isRateLimited', isTrue)
            .having((e) => e.statusCode, 'statusCode', 429),
      ),
    );

    await expectLater(
      service.createEmployee(
        const EmployeePayload(
          name: 'Bad User',
          email: 'not-an-email',
          position: 'Dev',
          department: 'Eng',
          employmentDate: '2020-01-01',
          status: EmployeeStatus.active,
        ),
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having(
              (e) => e.fieldErrors['email'],
              'email error',
              'The email field must be a valid email address.',
            ),
      ),
    );
  });
}
