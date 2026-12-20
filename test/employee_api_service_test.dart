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
  const testConfig = ApiConfig(baseUrl: 'https://dev.api.freshcatch.scashews.com');
  const sampleId = '6b274686355afd8916deeae4';
  const mgmtId = '6b274d9d4ad3b1cdd22401c7';

  Map<String, dynamic> sampleEmployeeJson({
    String status = 'active',
    bool highlight = true,
  }) {
    return {
      'id': sampleId,
      'name': 'Ava Patel',
      'email': 'ava.patel@example.com',
      'position': 'Engineering Manager',
      'department': 'Engineering',
      'employment_date': '2018-03-12T00:00:00.000Z',
      'status': status,
      'years_of_service': 8,
      'highlight_eligible': highlight,
      'active_and_experienced': highlight,
    };
  }

  test('register calls /api/management/register without Bearer token',
      () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/management/register');
      expect(options.headers.containsKey('Authorization'), isFalse);
      expect(options.data, {
        'username': 'interviewer',
        'email': 'interviewer@example.com',
        'password': 'Interview@123',
      });
      return _jsonResponse({
        'success': true,
        'message': 'Management account created successfully',
        'management': {
          'id': mgmtId,
          'username': 'interviewer',
          'email': 'interviewer@example.com',
          'isActive': true,
        },
      }, 201);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      enableLogging: false,
    );

    final result = await service.register(
      username: 'interviewer',
      email: 'interviewer@example.com',
      password: 'Interview@123',
    );

    expect(result.user.id, mgmtId);
    expect(result.user.username, 'interviewer');
    expect(result.message, 'Management account created successfully');
    expect(service.hasToken, isFalse);
  });

  test('login calls /api/management/login without Bearer and stores JWT token',
      () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/management/login');
      expect(options.headers.containsKey('Authorization'), isFalse);
      expect(options.data, {
        'username': 'interviewer',
        'password': 'Interview@123',
      });
      return _jsonResponse({
        'success': true,
        'message': 'Management login successful',
        'token': 'jwt-access-token',
        'management': {
          'id': mgmtId,
          'username': 'interviewer',
          'email': 'interviewer@example.com',
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      enableLogging: false,
    );

    final session = await service.login(
      username: 'interviewer',
      password: 'Interview@123',
    );
    expect(session.token, 'jwt-access-token');
    expect(session.user.username, 'interviewer');
    expect(service.accessToken, 'jwt-access-token');
  });

  test('getCurrentUser calls /api/management/profile with Bearer token',
      () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'GET');
      expect(options.path, '/api/management/profile');
      expect(options.headers['Authorization'], 'Bearer jwt-access-token');
      return _jsonResponse({
        'success': true,
        'management': {
          'id': mgmtId,
          'username': 'interviewer',
          'email': 'interviewer@example.com',
        },
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: false,
    );

    final user = await service.getCurrentUser();
    expect(user.id, mgmtId);
    expect(user.username, 'interviewer');
    expect(user.email, 'interviewer@example.com');
  });

  test('getEmployees parses { success, count, employees } with Bearer token',
      () async {
    final logs = <String>[];
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'GET');
      expect(options.path, '/api/employees');
      expect(options.headers['Authorization'], 'Bearer jwt-access-token');
      return _jsonResponse({
        'success': true,
        'count': 1,
        'employees': [sampleEmployeeJson()],
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: true,
      logWriter: logs.add,
    );
    final result = await service.getEmployees();

    expect(result.employees, hasLength(1));
    expect(result.employees.first.id, sampleId);
    expect(result.employees.first.employmentDate, '2018-03-12');
    expect(result.employees.first.highlightEligible, isTrue);
    expect(result.meta.total, 1);
    expect(logs.any((l) => l.contains('Bearer jwt-access-token')), isTrue);
  });

  test('createEmployee posts JSON with Bearer token and parses employee',
      () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'POST');
      expect(options.path, '/api/employees');
      expect(options.headers['Authorization'], 'Bearer jwt-access-token');
      return _jsonResponse({
        'success': true,
        'message': 'Employee created successfully',
        'employee': sampleEmployeeJson(),
      }, 201);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: false,
    );
    final created = await service.createEmployee(
      const EmployeePayload(
        name: 'Ava Patel',
        email: 'ava.patel@example.com',
        position: 'Engineering Manager',
        department: 'Engineering',
        employmentDate: '2018-03-12',
        status: EmployeeStatus.active,
      ),
    );
    expect(created.id, sampleId);
    expect(created.activeAndExperienced, isTrue);
  });

  test('updateEmployee sends PUT with Bearer token', () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'PUT');
      expect(options.path, '/api/employees/$sampleId');
      expect(options.headers['Authorization'], 'Bearer jwt-access-token');
      return _jsonResponse({
        'success': true,
        'message': 'Employee updated successfully',
        'employee': sampleEmployeeJson(status: 'inactive', highlight: false),
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: false,
    );
    final updated = await service.updateEmployee(
      sampleId,
      const EmployeePayload(
        name: 'Ava Patel',
        email: 'ava.patel@example.com',
        position: 'Engineering Manager',
        department: 'Engineering',
        employmentDate: '2018-03-12',
        status: EmployeeStatus.inactive,
      ),
    );
    expect(updated.status, EmployeeStatus.inactive);
    expect(updated.shouldHighlight, isFalse);
  });

  test('deleteEmployee sends DELETE with Bearer token', () async {
    final dio = _buildDio(testConfig, (options) async {
      expect(options.method, 'DELETE');
      expect(options.path, '/api/employees/$sampleId');
      expect(options.headers['Authorization'], 'Bearer jwt-access-token');
      return _jsonResponse({
        'success': true,
        'message': 'Employee deleted successfully',
      }, 200);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: false,
    );
    await expectLater(service.deleteEmployee(sampleId), completes);
  });

  test('parses { success: false, message } error format', () async {
    final dio = _buildDio(testConfig, (options) async {
      return _jsonResponse({
        'success': false,
        'message': 'Email already exists.',
      }, 409);
    });

    final service = EmployeeApiService(
      config: testConfig,
      dio: dio,
      initialToken: 'jwt-access-token',
      enableLogging: false,
    );
    await expectLater(
      service.createEmployee(
        const EmployeePayload(
          name: 'Ava Patel',
          email: 'ava.patel@example.com',
          position: 'Engineering Manager',
          department: 'Engineering',
          employmentDate: '2018-03-12',
          status: EmployeeStatus.active,
        ),
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isConflict, 'isConflict', isTrue)
            .having((e) => e.message, 'message', 'Email already exists.'),
      ),
    );
  });
}
