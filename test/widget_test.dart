import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employee_project/core/config/api_config.dart';
import 'package:employee_project/core/theme/app_theme.dart';
import 'package:employee_project/main.dart';
import 'package:employee_project/services/employee_api_service.dart';
import 'package:employee_project/services/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryTokenStorage implements TokenStorage {
  _InMemoryTokenStorage([this._token]);

  String? _token;

  @override
  Future<void> deleteToken() async => _token = null;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async => _token = token;
}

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

ResponseBody _jsonResponse(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

EmployeeApiService _buildMockService() {
  const config = ApiConfig(baseUrl: 'http://localhost:8000');
  final dio = Dio(BaseOptions(baseUrl: config.normalizedBaseUrl));
  dio.httpClientAdapter = _StubAdapter((options) async {
    if (options.path.endsWith('/api/health')) {
      return _jsonResponse({'status': 'ok'}, 200);
    }
    if (options.path.endsWith('/api/auth/register')) {
      return _jsonResponse({
        'data': {
          'token': '2|registered-sanctum-token',
          'user': {
            'id': 2,
            'name': 'Ava Patel',
            'username': 'ava-patel',
            'email': 'ava@example.com',
          },
        },
      }, 201);
    }
    if (options.path.endsWith('/api/auth/login')) {
      return _jsonResponse({
        'data': {
          'token': '1|test-sanctum-token',
          'user': {
            'id': 1,
            'name': 'Directory Admin',
            'username': 'directory-admin',
            'email': 'admin@example.com',
          },
        },
      }, 200);
    }
    if (options.path.endsWith('/api/auth/me')) {
      return _jsonResponse({
        'data': {
          'id': 1,
          'name': 'Directory Admin',
          'username': 'directory-admin',
          'email': 'admin@example.com',
        },
      }, 200);
    }
    if (options.path.endsWith('/api/auth/logout')) {
      return _jsonResponse({'message': 'Logged out successfully.'}, 200);
    }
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
        {
          'id': 2,
          'name': 'Noah Kim',
          'email': 'noah.kim@example.com',
          'position': 'Engineer',
          'department': 'Engineering',
          'employment_date': '2021-06-01',
          'status': 'active',
          'years_of_service': 5,
          'highlight_eligible': false,
        },
        {
          'id': 3,
          'name': 'Maya Lin',
          'email': 'maya.lin@example.com',
          'position': 'Principal Designer',
          'department': 'Design',
          'employment_date': '2017-01-15',
          'status': 'inactive',
          'years_of_service': 9,
          'highlight_eligible': false,
        },
      ],
      'meta': {
        'page': 1,
        'page_size': 20,
        'total': 3,
        'total_pages': 1,
      },
    }, 200);
  });

  return EmployeeApiService(
    config: config,
    dio: dio,
    enableLogging: false,
  );
}

void main() {
  testWidgets(
      'shows animated splash screen then routes to login when no token is saved',
      (WidgetTester tester) async {
    final apiService = _buildMockService();
    final tokenStorage = _InMemoryTokenStorage();

    await tester.pumpWidget(
      EmployeeManagementApp(
        apiService: apiService,
        tokenStorage: tokenStorage,
        splashDuration: const Duration(milliseconds: 300),
      ),
    );

    // Initially displays the animated splash screen while checking token.
    await tester.pump();
    expect(find.text('People, Tenure & Service Highlights'), findsOneWidget);

    // After splash animation completes, smoothly routes to LoginScreen.
    await tester.pumpAndSettle();
    expect(find.text('Employee Directory'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'directory-admin',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'super-secret-password',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // After login, employee directory appears with token persisted.
    expect(await tokenStorage.readToken(), '1|test-sanctum-token');
    expect(find.text('Hi, Directory Admin'), findsOneWidget);
    expect(find.text('Ava Patel'), findsOneWidget);
    expect(find.text('5+ yrs Highlighted'), findsOneWidget);

    apiService.dispose();
  });

  testWidgets('routes from splash to dashboard and highlights 5+ yrs in green',
      (WidgetTester tester) async {
    final apiService = _buildMockService();
    final tokenStorage = _InMemoryTokenStorage('1|test-sanctum-token');

    await tester.pumpWidget(
      EmployeeManagementApp(
        apiService: apiService,
        tokenStorage: tokenStorage,
        splashDuration: const Duration(milliseconds: 300),
      ),
    );

    // Splash appears first even when a token is saved.
    await tester.pump();
    expect(find.text('People, Tenure & Service Highlights'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Ava Patel'), findsOneWidget);
    expect(find.text('Noah Kim'), findsOneWidget);

    // Only Ava Patel (active, 8 yrs) receives the green highlighted badge.
    expect(find.text('5+ yrs Highlighted'), findsOneWidget);

    final avaCard = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('Ava Patel'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(avaCard.color, AppTheme.highlightBg);

    final noahCard = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('Noah Kim'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(noahCard.color, Colors.white);

    // Scroll to reveal the third employee (inactive, 9 yrs) below the fold.
    await tester.scrollUntilVisible(
      find.text('Maya Lin'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Maya Lin'), findsOneWidget);
    final mayaCard = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('Maya Lin'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(mayaCard.color, Colors.white);

    apiService.dispose();
  });

  testWidgets('navigates from login to register screen and creates account',
      (WidgetTester tester) async {
    final apiService = _buildMockService();
    final tokenStorage = _InMemoryTokenStorage();

    await tester.pumpWidget(
      EmployeeManagementApp(
        apiService: apiService,
        tokenStorage: tokenStorage,
        splashDuration: const Duration(milliseconds: 200),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Ava Patel');
    await tester.enterText(find.byType(TextFormField).at(1), 'ava-patel');
    await tester.enterText(find.byType(TextFormField).at(2), 'ava@example.com');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'strong-password-123',
    );
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'strong-password-123',
    );

    final submitButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(await tokenStorage.readToken(), '2|registered-sanctum-token');
    expect(find.text('Hi, Ava Patel'), findsOneWidget);

    apiService.dispose();
  });
}
