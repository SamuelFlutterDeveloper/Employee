import 'package:equatable/equatable.dart';

import '../models/employee.dart';
import 'employee_state.dart';

sealed class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => const [];
}

/// Dispatched on startup to check API health and load the first page.
final class EmployeesStarted extends EmployeeEvent {
  const EmployeesStarted();
}

/// Dispatched to refresh API health and reload the first page.
final class EmployeesRefreshed extends EmployeeEvent {
  const EmployeesRefreshed({this.showLoader = false});

  final bool showLoader;

  @override
  List<Object?> get props => [showLoader];
}

/// Dispatched when the user taps "Load more employees".
final class EmployeesLoadMoreRequested extends EmployeeEvent {
  const EmployeesLoadMoreRequested();
}

/// Dispatched whenever the search field text changes (debounced in the BLoC).
final class EmployeesSearchChanged extends EmployeeEvent {
  const EmployeesSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Internal event dispatched by the debounce timer to execute the search call.
final class EmployeesSearchSubmitted extends EmployeeEvent {
  const EmployeesSearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Dispatched when the user clears the search bar.
final class EmployeesSearchCleared extends EmployeeEvent {
  const EmployeesSearchCleared();
}

/// Dispatched when the user selects a filter chip (`All`, `Active`, `Inactive`,
/// or `5+ yrs`).
final class EmployeesFilterChanged extends EmployeeEvent {
  const EmployeesFilterChanged(this.filter);

  final EmployeeFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Dispatched after a detail/edit screen updates an employee on the server.
final class EmployeeUpdatedLocally extends EmployeeEvent {
  const EmployeeUpdatedLocally(this.employee);

  final Employee employee;

  @override
  List<Object?> get props => [employee];
}

/// Dispatched after a detail screen deletes an employee on the server.
final class EmployeeDeletedLocally extends EmployeeEvent {
  const EmployeeDeletedLocally(this.employeeId);

  final int employeeId;

  @override
  List<Object?> get props => [employeeId];
}

/// Dispatched to re-check `GET /api/health`.
final class HealthCheckRequested extends EmployeeEvent {
  const HealthCheckRequested();
}
