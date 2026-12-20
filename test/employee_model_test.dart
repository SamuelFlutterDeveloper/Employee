import 'package:employee_project/core/config/api_config.dart';
import 'package:employee_project/models/auth_user.dart';
import 'package:employee_project/models/employee.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig', () {
    test('defaults to https://dev.api.freshcatch.scashews.com', () {
      expect(
        ApiConfig.defaultBaseUrl,
        'https://dev.api.freshcatch.scashews.com',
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

  group('Management auth models', () {
    test('parses register response envelope', () {
      final result = RegisterResult.fromJson({
        'success': true,
        'message': 'Management account created successfully',
        'management': {
          'id': '6b274d9d4ad3b1cdd22401c7',
          'username': 'interviewer',
          'email': 'interviewer@example.com',
          'isActive': true,
        },
      });

      expect(result.message, 'Management account created successfully');
      expect(result.user.id, '6b274d9d4ad3b1cdd22401c7');
      expect(result.user.username, 'interviewer');
      expect(result.user.email, 'interviewer@example.com');
      expect(result.user.isActive, isTrue);
      expect(result.user.initials, 'IN');
    });

    test('parses login response envelope with top-level token', () {
      final session = AuthSession.fromJson({
        'success': true,
        'message': 'Management login successful',
        'token': 'jwt.token.here',
        'management': {
          'id': '6b274d9d4ad3b1cdd22401c7',
          'username': 'interviewer',
          'email': 'interviewer@example.com',
        },
      });

      expect(session.token, 'jwt.token.here');
      expect(session.user.username, 'interviewer');
      expect(session.user.displayName, 'interviewer');
      expect(session.user.isActive, isTrue);
    });
  });

  group('Employee model', () {
    test('parses string ID, ISO date, and derived flags from API JSON', () {
      final employee = Employee.fromJson({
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
      });

      expect(employee.id, '6b274686355afd8916deeae4');
      expect(employee.name, 'Ava Patel');
      expect(employee.initials, 'AP');
      expect(employee.employmentDate, '2018-03-12');
      expect(employee.isActive, isTrue);
      expect(employee.yearsOfService, 8);
      expect(employee.highlightEligible, isTrue);
      expect(employee.activeAndExperienced, isTrue);
      expect(employee.shouldHighlight, isTrue);
      expect(employee.tenureLabel, '8 yrs');
    });

    test('parses { success, count, employees } list envelope', () {
      final response = EmployeeListResponse.fromJson({
        'success': true,
        'count': 1,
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
        ],
      });

      expect(response.meta.total, 1);
      expect(response.employees, hasLength(1));
      expect(response.employees.first.id, '6b274686355afd8916deeae4');
    });

    test('request payload normalizes date and excludes derived fields', () {
      const payload = EmployeePayload(
        name: ' Sam Lee ',
        email: ' sam.lee@example.com ',
        position: 'Engineer',
        department: 'Engineering',
        employmentDate: '2020-01-10T00:00:00.000Z',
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
      expect(json.containsKey('active_and_experienced'), isFalse);
    });
  });
}
