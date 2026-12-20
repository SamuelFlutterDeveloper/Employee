import 'package:equatable/equatable.dart';

import '../models/employee.dart';
import '../services/api_exception.dart';

/// Filter options shown above the employee directory list.
enum EmployeeFilter {
  all('All'),
  active('Active'),
  inactive('Inactive'),
  highlighted('5+ yrs');

  const EmployeeFilter(this.label);
  final String label;
}

/// High-level fetch status for the employee directory.
enum EmployeeLoadStatus {
  initial,
  loading,
  success,
  failure,
}

class EmployeeState extends Equatable {
  const EmployeeState({
    this.status = EmployeeLoadStatus.initial,
    this.employees = const [],
    this.meta = const PaginationMeta(
      page: 1,
      pageSize: 20,
      total: 0,
      totalPages: 0,
    ),
    this.searchQuery = '',
    this.filter = EmployeeFilter.all,
    this.isLoadingMore = false,
    this.error,
  });

  final EmployeeLoadStatus status;
  final List<Employee> employees;
  final PaginationMeta meta;
  final String searchQuery;
  final EmployeeFilter filter;
  final bool isLoadingMore;
  final ApiException? error;

  bool get isLoading =>
      status == EmployeeLoadStatus.initial ||
      status == EmployeeLoadStatus.loading;
  bool get hasMore => meta.hasMore;
  int get totalCount => meta.total;
  int get loadedCount => employees.length;
  int get highlightedCount =>
      employees.where((e) => e.shouldHighlight).length;
  int get activeLoadedCount => employees.where((e) => e.isActive).length;

  /// Employees displayed after applying search, status, and `5+ yrs` filters.
  List<Employee> get visibleEmployees {
    final trimmedQuery = searchQuery.trim().toLowerCase();
    return employees.where((employee) {
      final matchesFilter = switch (filter) {
        EmployeeFilter.all => true,
        EmployeeFilter.active => employee.isActive,
        EmployeeFilter.inactive => !employee.isActive,
        EmployeeFilter.highlighted => employee.shouldHighlight,
      };
      if (!matchesFilter) return false;
      if (trimmedQuery.isEmpty) return true;
      return employee.name.toLowerCase().contains(trimmedQuery) ||
          employee.email.toLowerCase().contains(trimmedQuery) ||
          employee.position.toLowerCase().contains(trimmedQuery) ||
          employee.department.toLowerCase().contains(trimmedQuery);
    }).toList();
  }

  EmployeeState copyWith({
    EmployeeLoadStatus? status,
    List<Employee>? employees,
    PaginationMeta? meta,
    String? searchQuery,
    EmployeeFilter? filter,
    bool? isLoadingMore,
    ApiException? error,
    bool clearError = false,
  }) {
    return EmployeeState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      meta: meta ?? this.meta,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        status,
        employees,
        meta,
        searchQuery,
        filter,
        isLoadingMore,
        error,
      ];
}
