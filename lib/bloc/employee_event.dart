import 'package:equatable/equatable.dart';

import '../models/employee.dart';
import 'employee_state.dart';

sealed class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => const [];
}

final class EmployeesStarted extends EmployeeEvent {
  const EmployeesStarted();
}

final class EmployeesRefreshed extends EmployeeEvent {
  const EmployeesRefreshed({this.showLoader = false});

  final bool showLoader;

  @override
  List<Object?> get props => [showLoader];
}

final class EmployeesLoadMoreRequested extends EmployeeEvent {
  const EmployeesLoadMoreRequested();
}

final class EmployeesSearchChanged extends EmployeeEvent {
  const EmployeesSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class EmployeesSearchSubmitted extends EmployeeEvent {
  const EmployeesSearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class EmployeesSearchCleared extends EmployeeEvent {
  const EmployeesSearchCleared();
}

final class EmployeesFilterChanged extends EmployeeEvent {
  const EmployeesFilterChanged(this.filter);

  final EmployeeFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class EmployeeUpdatedLocally extends EmployeeEvent {
  const EmployeeUpdatedLocally(this.employee);

  final Employee employee;

  @override
  List<Object?> get props => [employee];
}

final class EmployeeDeletedLocally extends EmployeeEvent {
  const EmployeeDeletedLocally(this.employeeId);

  final String employeeId;

  @override
  List<Object?> get props => [employeeId];
}
