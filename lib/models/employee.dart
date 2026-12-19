import 'package:equatable/equatable.dart';

/// Supported employment statuses defined by the REST API.
enum EmployeeStatus {
  active('active', 'Active'),
  inactive('inactive', 'Inactive');

  const EmployeeStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static EmployeeStatus fromApiValue(String? value) {
    return value?.toLowerCase() == 'inactive'
        ? EmployeeStatus.inactive
        : EmployeeStatus.active;
  }
}

/// Read-only employee model returned by the Employee Management API.
class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.position,
    required this.department,
    required this.employmentDate,
    required this.status,
    required this.yearsOfService,
    required this.highlightEligible,
  });

  final int id;
  final String name;
  final String email;
  final String position;
  final String department;

  /// ISO calendar date string formatted as `YYYY-MM-DD`.
  final String employmentDate;
  final EmployeeStatus status;

  /// Server-derived completed calendar years of service.
  final int yearsOfService;

  /// Server-derived highlight flag (`true` only when active and > 5 years).
  final bool highlightEligible;

  bool get isActive => status == EmployeeStatus.active;

  /// Whether this employee should be highlighted in green in the UI.
  ///
  /// Uses the API's derived `highlight_eligible` flag, which equals
  /// `status == "active" && years_of_service > 5`.
  bool get shouldHighlight => highlightEligible;

  /// Up to two uppercase initials for the circular avatar badge.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Human-readable tenure label, e.g. `"8 yrs"`, `"1 yr"`, `"< 1 yr"`.
  String get tenureLabel {
    if (yearsOfService <= 0) return '< 1 yr';
    if (yearsOfService == 1) return '1 yr';
    return '$yearsOfService yrs';
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    final status = EmployeeStatus.fromApiValue(json['status'] as String?);
    final yearsOfService = (json['years_of_service'] as num?)?.toInt() ?? 0;
    final rawHighlight = json['highlight_eligible'];
    final highlightEligible = rawHighlight is bool
        ? rawHighlight
        : status == EmployeeStatus.active && yearsOfService > 5;

    return Employee(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String? ?? '').trim(),
      email: (json['email'] as String? ?? '').trim(),
      position: (json['position'] as String? ?? '').trim(),
      department: (json['department'] as String? ?? '').trim(),
      employmentDate: (json['employment_date'] as String? ?? '').trim(),
      status: status,
      yearsOfService: yearsOfService,
      highlightEligible: highlightEligible,
    );
  }

  Employee copyWith({
    int? id,
    String? name,
    String? email,
    String? position,
    String? department,
    String? employmentDate,
    EmployeeStatus? status,
    int? yearsOfService,
    bool? highlightEligible,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      position: position ?? this.position,
      department: department ?? this.department,
      employmentDate: employmentDate ?? this.employmentDate,
      status: status ?? this.status,
      yearsOfService: yearsOfService ?? this.yearsOfService,
      highlightEligible: highlightEligible ?? this.highlightEligible,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        position,
        department,
        employmentDate,
        status,
        yearsOfService,
        highlightEligible,
      ];
}

/// Editable fields sent when creating or updating an employee.
///
/// Derived fields (`id`, `years_of_service`, `highlight_eligible`) are
/// intentionally excluded per the API contract.
class EmployeePayload {
  const EmployeePayload({
    required this.name,
    required this.email,
    required this.position,
    required this.department,
    required this.employmentDate,
    required this.status,
  });

  final String name;
  final String email;
  final String position;
  final String department;
  final String employmentDate;
  final EmployeeStatus status;

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name.trim(),
      'email': email.trim(),
      'position': position.trim(),
      'department': department.trim(),
      'employment_date': employmentDate.trim(),
      'status': status.apiValue,
    };
  }

  /// Returns only fields whose values changed relative to [original] for
  /// `PATCH /api/employees/{id}`.
  Map<String, dynamic> toPatchJson(Employee original) {
    final patch = <String, dynamic>{};
    if (name.trim() != original.name) {
      patch['name'] = name.trim();
    }
    if (email.trim() != original.email) {
      patch['email'] = email.trim();
    }
    if (position.trim() != original.position) {
      patch['position'] = position.trim();
    }
    if (department.trim() != original.department) {
      patch['department'] = department.trim();
    }
    if (employmentDate.trim() != original.employmentDate) {
      patch['employment_date'] = employmentDate.trim();
    }
    if (status != original.status) {
      patch['status'] = status.apiValue;
    }
    return patch;
  }
}

/// Pagination metadata returned by `GET /api/employees`.
class PaginationMeta extends Equatable {
  const PaginationMeta({
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  bool get hasMore => totalPages > 0 && page < totalPages;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [page, pageSize, total, totalPages];
}

/// Envelope returned by `GET /api/employees`.
class EmployeeListResponse {
  const EmployeeListResponse({
    required this.employees,
    required this.meta,
  });

  final List<Employee> employees;
  final PaginationMeta meta;

  factory EmployeeListResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] as List<dynamic>? ?? const [];
    final employees = rawData
        .whereType<Map<String, dynamic>>()
        .map(Employee.fromJson)
        .toList();
    final rawMeta = json['meta'] as Map<String, dynamic>? ?? const {};
    return EmployeeListResponse(
      employees: employees,
      meta: PaginationMeta.fromJson(rawMeta),
    );
  }
}
