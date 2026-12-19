import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/employee.dart';
import '../services/api_exception.dart';
import '../services/employee_api_service.dart';
import 'employee_event.dart';
import 'employee_state.dart';

/// Manages the Employee Management directory state using `flutter_bloc`.
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  EmployeeBloc({
    required EmployeeApiService apiService,
    this.pageSize = 20,
  })  : _apiService = apiService,
        super(
          EmployeeState(
            meta: PaginationMeta(
              page: 1,
              pageSize: pageSize,
              total: 0,
              totalPages: 0,
            ),
          ),
        ) {
    on<EmployeesStarted>(_onStarted);
    on<EmployeesRefreshed>(_onRefreshed);
    on<EmployeesLoadMoreRequested>(_onLoadMore);
    on<EmployeesSearchChanged>(_onSearchChanged);
    on<EmployeesSearchSubmitted>(_onSearchSubmitted);
    on<EmployeesSearchCleared>(_onSearchCleared);
    on<EmployeesFilterChanged>(_onFilterChanged);
    on<EmployeeUpdatedLocally>(_onUpdatedLocally);
    on<EmployeeDeletedLocally>(_onDeletedLocally);
    on<HealthCheckRequested>(_onHealthCheck);
  }

  final EmployeeApiService _apiService;
  final int pageSize;
  Timer? _searchDebounce;

  EmployeeStatus? _apiStatusFor(EmployeeFilter filter) {
    return switch (filter) {
      EmployeeFilter.all => null,
      EmployeeFilter.active => EmployeeStatus.active,
      EmployeeFilter.highlighted => EmployeeStatus.active,
      EmployeeFilter.inactive => EmployeeStatus.inactive,
    };
  }

  Future<void> _onStarted(
    EmployeesStarted event,
    Emitter<EmployeeState> emit,
  ) async {
    await Future.wait([
      _checkHealth(emit),
      _fetchFirstPage(emit, showLoader: true),
    ]);
  }

  Future<void> _onRefreshed(
    EmployeesRefreshed event,
    Emitter<EmployeeState> emit,
  ) async {
    await Future.wait([
      _checkHealth(emit),
      _fetchFirstPage(emit, showLoader: event.showLoader),
    ]);
  }

  Future<void> _onHealthCheck(
    HealthCheckRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    await _checkHealth(emit);
  }

  Future<void> _checkHealth(Emitter<EmployeeState> emit) async {
    emit(state.copyWith(healthStatus: HealthStatus.checking));
    try {
      final ok = await _apiService.checkHealth();
      emit(
        state.copyWith(
          healthStatus: ok ? HealthStatus.healthy : HealthStatus.unhealthy,
        ),
      );
    } on ApiException {
      emit(state.copyWith(healthStatus: HealthStatus.unhealthy));
    }
  }

  Future<void> _fetchFirstPage(
    Emitter<EmployeeState> emit, {
    required bool showLoader,
    String? queryOverride,
    EmployeeFilter? filterOverride,
  }) async {
    if (showLoader) {
      emit(
        state.copyWith(
          status: EmployeeLoadStatus.loading,
          clearError: true,
        ),
      );
    }

    final query = queryOverride ?? state.searchQuery;
    final filter = filterOverride ?? state.filter;

    try {
      final response = await _apiService.getEmployees(
        page: 1,
        pageSize: pageSize,
        query: query,
        status: _apiStatusFor(filter),
      );
      emit(
        state.copyWith(
          status: EmployeeLoadStatus.success,
          employees: response.employees,
          meta: response.meta,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: state.employees.isEmpty
              ? EmployeeLoadStatus.failure
              : EmployeeLoadStatus.success,
          error: e,
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    EmployeesLoadMoreRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final response = await _apiService.getEmployees(
        page: state.meta.page + 1,
        pageSize: pageSize,
        query: state.searchQuery,
        status: _apiStatusFor(state.filter),
      );
      final existingIds = state.employees.map((e) => e.id).toSet();
      final additions =
          response.employees.where((e) => !existingIds.contains(e.id));
      emit(
        state.copyWith(
          status: EmployeeLoadStatus.success,
          employees: [...state.employees, ...additions],
          meta: response.meta,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(isLoadingMore: false, error: e));
    }
  }

  void _onSearchChanged(
    EmployeesSearchChanged event,
    Emitter<EmployeeState> emit,
  ) {
    if (event.query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: event.query));
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed) {
        add(EmployeesSearchSubmitted(event.query));
      }
    });
  }

  Future<void> _onSearchSubmitted(
    EmployeesSearchSubmitted event,
    Emitter<EmployeeState> emit,
  ) async {
    if (event.query != state.searchQuery) return;
    await _fetchFirstPage(emit, showLoader: true, queryOverride: event.query);
  }

  Future<void> _onSearchCleared(
    EmployeesSearchCleared event,
    Emitter<EmployeeState> emit,
  ) async {
    _searchDebounce?.cancel();
    if (state.searchQuery.isEmpty) return;
    emit(state.copyWith(searchQuery: ''));
    await _fetchFirstPage(emit, showLoader: true, queryOverride: '');
  }

  Future<void> _onFilterChanged(
    EmployeesFilterChanged event,
    Emitter<EmployeeState> emit,
  ) async {
    if (event.filter == state.filter) return;
    final previousApiStatus = _apiStatusFor(state.filter);
    final nextApiStatus = _apiStatusFor(event.filter);
    emit(state.copyWith(filter: event.filter));

    if (previousApiStatus != nextApiStatus) {
      await _fetchFirstPage(
        emit,
        showLoader: true,
        filterOverride: event.filter,
      );
    }
  }

  Future<void> _onUpdatedLocally(
    EmployeeUpdatedLocally event,
    Emitter<EmployeeState> emit,
  ) async {
    final index = state.employees.indexWhere((e) => e.id == event.employee.id);
    if (index != -1) {
      final updatedList = [...state.employees];
      updatedList[index] = event.employee;
      emit(state.copyWith(employees: updatedList));
    }
    await _fetchFirstPage(emit, showLoader: false);
  }

  Future<void> _onDeletedLocally(
    EmployeeDeletedLocally event,
    Emitter<EmployeeState> emit,
  ) async {
    final filtered =
        state.employees.where((e) => e.id != event.employeeId).toList();
    final nextTotal = (state.meta.total - 1).clamp(0, state.meta.total);
    emit(
      state.copyWith(
        employees: filtered,
        meta: PaginationMeta(
          page: state.meta.page,
          pageSize: state.meta.pageSize,
          total: nextTotal,
          totalPages: state.meta.totalPages,
        ),
      ),
    );
    await _fetchFirstPage(emit, showLoader: false);
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
