import 'package:equatable/equatable.dart';

/// Supported employment statuses defined by the Employee Management API.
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

/// Normalizes date strings returned by the API (such as
/// `"2018-03-12T00:00:00.000Z"`) into `"YYYY-MM-DD"`.
String normalizeEmploymentDate(String? raw) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.isEmpty) return '';
  final match = RegExp(r'^(\d{4}-\d{2}-\d{2})').firstMatch(trimmed);
  if (match != null) {
    return match.group(1)!;
  }
  final parsed = DateTime.tryParse(trimmed);
  if (parsed != null) {
    final y = parsed.year.toString().padLeft(4, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final d = parsed.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
  return trimmed;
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
    required this.activeAndExperienced,
  });

  /// Database identifier (supports string IDs such as `"6b274686355afd8916deeae4"`).
  final String id;
  final String name;
  final String email;
  final String position;
  final String department;

  /// Normalized calendar date formatted as `YYYY-MM-DD`.
  final String employmentDate;
  final EmployeeStatus status;

  /// Server-derived completed calendar years of service.
  final int yearsOfService;

  /// Server-derived highlight flag (`true` only when active and > 5 years).
  final bool highlightEligible;

  /// Server-derived flag matching active employees with > 5 completed years.
  final bool activeAndExperienced;

  bool get isActive => status == EmployeeStatus.active;

  /// Whether this employee should be highlighted in green in the UI.
  bool get shouldHighlight => highlightEligible || activeAndExperienced;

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

  /// Converts this employee into an [EmployeePayload] (used for full updates).
  EmployeePayload toPayload({EmployeeStatus? statusOverride}) {
    return EmployeePayload(
      name: name,
      email: email,
      position: position,
      department: department,
      employmentDate: employmentDate,
      status: statusOverride ?? status,
    );
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    final status = EmployeeStatus.fromApiValue(json['status'] as String?);
    final yearsOfService = (json['years_of_service'] as num?)?.toInt() ?? 0;
    final rawHighlight = json['highlight_eligible'];
    final rawExperienced = json['active_and_experienced'];
    final fallbackEligible =
        status == EmployeeStatus.active && yearsOfService > 5;

    final highlightEligible =
        rawHighlight is bool ? rawHighlight : fallbackEligible;
    final activeAndExperienced =
        rawExperienced is bool ? rawExperienced : highlightEligible;

    return Employee(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] as String? ?? '').trim(),
      email: (json['email'] as String? ?? '').trim(),
      position: (json['position'] as String? ?? '').trim(),
      department: (json['department'] as String? ?? '').trim(),
      employmentDate: normalizeEmploymentDate(
        json['employment_date'] as String?,
      ),
      status: status,
      yearsOfService: yearsOfService,
      highlightEligible: highlightEligible,
      activeAndExperienced: activeAndExperienced,
    );
  }

  Employee copyWith({
    String? id,
    String? name,
    String? email,
    String? position,
    String? department,
    String? employmentDate,
    EmployeeStatus? status,
    int? yearsOfService,
    bool? highlightEligible,
    bool? activeAndExperienced,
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
      activeAndExperienced: activeAndExperienced ?? this.activeAndExperienced,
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
        activeAndExperienced,
      ];
}

/// Editable fields sent when creating or updating an employee.
///
/// Derived fields (`id`, `years_of_service`, `highlight_eligible`,
/// `active_and_experienced`) are intentionally excluded.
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

  Map<String, dynamic> toRequestJson() {
    return {
      'name': name.trim(),
      'email': email.trim(),
      'position': position.trim(),
      'department': department.trim(),
      'employment_date': normalizeEmploymentDate(employmentDate),
      'status': status.apiValue,
    };
  }

  Map<String, dynamic> toCreateJson() => toRequestJson();

  Map<String, dynamic> toUpdateJson() => toRequestJson();
}

/// Pagination/count metadata returned by `GET /api/employees`.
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

  factory PaginationMeta.fromJson(
    Map<String, dynamic> json, {
    required int itemCount,
    int fallbackPageSize = 20,
  }) {
    final total = (json['total'] as num?)?.toInt() ?? itemCount;
    final page = (json['page'] as num?)?.toInt() ?? 1;
    final pageSize = (json['page_size'] as num?)?.toInt() ?? fallbackPageSize;
    final totalPages = (json['total_pages'] as num?)?.toInt() ??
        (total == 0 ? 0 : 1);

    return PaginationMeta(
      page: page,
      pageSize: pageSize,
      total: total,
      totalPages: totalPages,
    );
  }

  @override
  List<Object?> get props => [page, pageSize, total, totalPages];
}

/// Envelope returned by `GET /api/employees`.
///
/// Supports the `{ "success": true, "count": 1, "employees": [...] }` contract
/// as well as `{ "data": [...], "meta": { ... } }`.
class EmployeeListResponse {
  const EmployeeListResponse({
    required this.employees,
    required this.meta,
  });

  final List<Employee> employees;
  final PaginationMeta meta;

  factory EmployeeListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['employees'] ?? json['data'];
    final employees = (rawList is List<dynamic> ? rawList : const [])
        .whereType<Map>()
        .map(
          (item) => Employee.fromJson(
            item.map((k, v) => MapEntry(k.toString(), v)),
          ),
        )
        .toList();

    final rawMeta = json['meta'];
    final count = (json['count'] as num?)?.toInt() ?? employees.length;

    final meta = rawMeta is Map<String, dynamic>
        ? PaginationMeta.fromJson(rawMeta, itemCount: count)
        : PaginationMeta(
            page: 1,
            pageSize: employees.isEmpty ? 20 : employees.length,
            total: count,
            totalPages: count == 0 ? 0 : 1,
          );

    return EmployeeListResponse(
      employees: employees,
      meta: meta,
    );
  }
}
