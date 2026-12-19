import 'package:employee_project/core/config/api_config.dart';
import 'package:employee_project/models/auth_user.dart';
import 'package:employee_project/models/employee.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig', () {
    test('defaults to https://advancemedical.co.in/php-api', () {
      expect(
        ApiConfig.defaultBaseUrl,
        'https://advancemedical.co.in/php-api',
      );
    });

    test('normalizes trailing slashes and /api suffix', () {
      expect(
        ApiConfig.normalizeBaseUrl('http://localhost:8000/'),
        'http://localhost:8000',
      );
      expect(
        ApiConfig.normalizeBaseUrl('https://api.example.com/api/'),
        'https://api.example.com',
      );
    });
  });

  group('Auth models', () {
    test('parses login session envelope', () {
      final session = AuthSession.fromJson({
        'data': {
          'token': '1|plain-text-token',
          'user': {
            'id': 1,
            'name': 'Directory Admin',
            'username': 'directory-admin',
            'email': 'admin@example.com',
          },
        },
      });

      expect(session.token, '1|plain-text-token');
      expect(session.user.name, 'Directory Admin');
      expect(session.user.username, 'directory-admin');
      expect(session.user.initials, 'DA');
    });
  });

  group('Employee model', () {
    test('parses API JSON including derived fields', () {
      final employee = Employee.fromJson({
        'id': 1,
        'name': 'Ava Patel',
        'email': 'ava.patel@example.com',
        'position': 'Engineering Manager',
        'department': 'Engineering',
        'employment_date': '2018-03-12',
        'status': 'active',
        'years_of_service': 8,
        'highlight_eligible': true,
      });

      expect(employee.id, 1);
      expect(employee.name, 'Ava Patel');
      expect(employee.initials, 'AP');
      expect(employee.isActive, isTrue);
      expect(employee.yearsOfService, 8);
      expect(employee.highlightEligible, isTrue);
      expect(employee.shouldHighlight, isTrue);
      expect(employee.tenureLabel, '8 yrs');
    });

    test('computes fallback highlight rule strictly (> 5 years and active)', () {
      final activeFive = Employee.fromJson({
        'id': 2,
        'name': 'Noah Kim',
        'email': 'noah@example.com',
        'position': 'Engineer',
        'department': 'Engineering',
        'employment_date': '2021-01-01',
        'status': 'active',
        'years_of_service': 5,
      });
      expect(activeFive.shouldHighlight, isFalse);

      final inactiveEight = Employee.fromJson({
        'id': 3,
        'name': 'Maya Lin',
        'email': 'maya@example.com',
        'position': 'Lead',
        'department': 'Product',
        'employment_date': '2017-01-01',
        'status': 'inactive',
        'years_of_service': 8,
      });
      expect(inactiveEight.shouldHighlight, isFalse);

      final activeSix = Employee.fromJson({
        'id': 4,
        'name': 'Sam Lee',
        'email': 'sam@example.com',
        'position': 'Engineer',
        'department': 'Engineering',
        'employment_date': '2020-01-10',
        'status': 'active',
        'years_of_service': 6,
      });
      expect(activeSix.shouldHighlight, isTrue);
    });

    test('create payload excludes derived fields', () {
      const payload = EmployeePayload(
        name: ' Sam Lee ',
        email: ' sam.lee@example.com ',
        position: 'Engineer',
        department: 'Engineering',
        employmentDate: '2020-01-10',
        status: EmployeeStatus.active,
      );

      final json = payload.toCreateJson();
      expect(json, {
        'name': 'Sam Lee',
        'email': 'sam.lee@example.com',
        'position': 'Engineer',
        'department': 'Engineering',
        'employment_date': '2020-01-10',
        'status': 'active',
      });
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('years_of_service'), isFalse);
      expect(json.containsKey('highlight_eligible'), isFalse);
    });

    test('patch payload includes only changed fields', () {
      final original = Employee.fromJson({
        'id': 1,
        'name': 'Ava Patel',
        'email': 'ava.patel@example.com',
        'position': 'Engineering Manager',
        'department': 'Engineering',
        'employment_date': '2018-03-12',
        'status': 'active',
        'years_of_service': 8,
        'highlight_eligible': true,
      });

      const payload = EmployeePayload(
        name: 'Ava Patel',
        email: 'ava.patel@example.com',
        position: 'Engineering Manager',
        department: 'Engineering',
        employmentDate: '2018-03-12',
        status: EmployeeStatus.inactive,
      );

      expect(payload.toPatchJson(original), {'status': 'inactive'});
    });
  });
}
