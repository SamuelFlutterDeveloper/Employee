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
  const config = ApiConfig(baseUrl: 'https://dev.api.freshcatch.scashews.com');
  final dio = Dio(BaseOptions(baseUrl: config.normalizedBaseUrl));
  dio.httpClientAdapter = _StubAdapter((options) async {
    if (options.path.endsWith('/api/management/register')) {
      return _jsonResponse({
        'success': true,
        'message': 'Management account created successfully',
        'management': {
          'id': '6b274d9d4ad3b1cdd22401c7',
          'username': 'interviewer',
          'email': 'interviewer@example.com',
          'isActive': true,
        },
      }, 201);
    }
    if (options.path.endsWith('/api/management/login')) {
      return _jsonResponse({
        'success': true,
        'message': 'Management login successful',
        'token': 'jwt-test-token',
        'management': {
          'id': '6b274d9d4ad3b1cdd22401c7',
          'username': 'interviewer',
          'email': 'interviewer@example.com',
        },
      }, 200);
    }
    if (options.path.endsWith('/api/management/profile')) {
      return _jsonResponse({
        'success': true,
        'management': {
          'id': '6b274d9d4ad3b1cdd22401c7',
          'username': 'interviewer',
          'email': 'interviewer@example.com',
        },
      }, 200);
    }
    return _jsonResponse({
      'success': true,
      'count': 3,
      'employees': [
        {
          'id': '6b274686355afd8916deeae4',
          'name': 'Ava Patel',
          'email': 'ava.patel@example.com',
          'position': 'Engineering Manager',
          'department': 'Engineering',
          'employment_date': '2018-03-12T00:00:00.000Z',
          'status': 'active',
          'years_of_service': 8,
          'highlight_eligible': true,
          'active_and_experienced': true,
        },
        {
          'id': '6b274686355afd8916deeae5',
          'name': 'Noah Kim',
          'email': 'noah.kim@example.com',
          'position': 'Engineer',
          'department': 'Engineering',
          'employment_date': '2021-06-01T00:00:00.000Z',
          'status': 'active',
          'years_of_service': 5,
          'highlight_eligible': false,
          'active_and_experienced': false,
        },
        {
          'id': '6b274686355afd8916deeae6',
          'name': 'Maya Lin',
          'email': 'maya.lin@example.com',
          'position': 'Principal Designer',
          'department': 'Design',
          'employment_date': '2017-01-15T00:00:00.000Z',
          'status': 'inactive',
          'years_of_service': 9,
          'highlight_eligible': false,
          'active_and_experienced': false,
        },
      ],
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
      'splash routes to login when no token is saved and signs in to dashboard',
      (WidgetTester tester) async {
    final apiService = _buildMockService();
    final tokenStorage = _InMemoryTokenStorage();

    await tester.pumpWidget(
      EmployeeManagementApp(
        apiService: apiService,
        tokenStorage: tokenStorage,
        splashDuration: const Duration(milliseconds: 250),
      ),
    );

    await tester.pump();
    expect(find.text('People, Tenure & Service Highlights'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'interviewer');
    await tester.enterText(find.byType(TextFormField).at(1), 'Interview@123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(await tokenStorage.readToken(), 'jwt-test-token');
    expect(find.text('Hi, interviewer'), findsOneWidget);
    expect(find.text('Ava Patel'), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsWidgets);

    apiService.dispose();
  });

  testWidgets('register creates management account then returns to login',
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

    await tester.enterText(find.byType(TextFormField).at(0), 'interviewer');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'interviewer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Interview@123');

    final submitButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Returns to login screen with success message & prefilled username.
    expect(find.text('Sign In'), findsOneWidget);
    expect(
      find.text(
        'Management account created successfully. Please sign in to continue.',
      ),
      findsOneWidget,
    );
    expect(await tokenStorage.readToken(), isNull);

    apiService.dispose();
  });

  testWidgets('routes from splash to dashboard and highlights 5+ yrs in green',
      (WidgetTester tester) async {
    final apiService = _buildMockService();
    final tokenStorage = _InMemoryTokenStorage('jwt-test-token');

    await tester.pumpWidget(
      EmployeeManagementApp(
        apiService: apiService,
        tokenStorage: tokenStorage,
        splashDuration: const Duration(milliseconds: 250),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ava Patel'), findsOneWidget);
    expect(find.text('Noah Kim'), findsOneWidget);
    expect(find.text('5+ yrs'), findsWidgets);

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
}
