import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/employee_bloc.dart';
import '../bloc/employee_event.dart';
import '../bloc/employee_state.dart';
import '../core/theme/app_theme.dart';
import '../models/employee.dart';
import '../widgets/employee_card.dart';
import '../widgets/summary_stats_bar.dart';
import '../widgets/user_profile_sheet.dart';
import 'employee_detail_screen.dart';
import 'employee_form_screen.dart';

/// Main employee directory screen powered by [EmployeeBloc].
///
/// Displays summary metrics, the green highlight rule legend, debounced search,
/// status filters, pagination, pull-to-refresh, and quick CRUD navigation.
class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm() async {
    final created = await Navigator.of(context).push<Employee>(
      MaterialPageRoute(
        builder: (_) => const EmployeeFormScreen(),
      ),
    );
    if (created != null && mounted) {
      context.read<EmployeeBloc>().add(const EmployeesRefreshed());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${created.name} added to the directory.'),
          backgroundColor: AppTheme.highlightAccent,
        ),
      );
    }
  }

  Future<void> _openDetail(Employee employee) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EmployeeDetailScreen(employee: employee),
      ),
    );
    if (deleted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${employee.name} was deleted.'),
          backgroundColor: AppTheme.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.select((AuthBloc bloc) => bloc.state.user);

    return BlocListener<EmployeeBloc, EmployeeState>(
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          (current.error?.isUnauthorized ?? false),
      listener: (context, state) {
        context.read<AuthBloc>().add(
              AuthSessionExpired(
                state.error?.message ??
                    'Your session has expired. Please sign in again.',
              ),
            );
      },
      child: BlocBuilder<EmployeeBloc, EmployeeState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Employees'),
                  Text(
                    authUser != null
                        ? 'Hi, ${authUser.name}'
                        : 'Employee Management Directory',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              actions: [
                _HealthBadge(
                  status: state.healthStatus,
                  onTap: () => context
                      .read<EmployeeBloc>()
                      .add(const HealthCheckRequested()),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: () => context
                      .read<EmployeeBloc>()
                      .add(const EmployeesRefreshed(showLoader: true)),
                  icon: const Icon(Icons.refresh_rounded),
                ),
                if (authUser != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12, left: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => UserProfileSheet.show(context, authUser),
                      child: Tooltip(
                        message: '${authUser.name} (@${authUser.username})',
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: AppTheme.primary,
                          child: Text(
                            authUser.initials,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: _openCreateForm,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text(
                'Add',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            body: _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, EmployeeState state) {
    final bloc = context.read<EmployeeBloc>();

    return RefreshIndicator(
      color: AppTheme.highlightAccent,
      onRefresh: () async {
        final future = bloc.stream.firstWhere(
          (s) => !s.isLoading && s.healthStatus != HealthStatus.checking,
        );
        bloc.add(const EmployeesRefreshed());
        await future;
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SummaryStatsBar(
                    total: state.totalCount,
                    activeLoaded: state.activeLoadedCount,
                    highlightedLoaded: state.highlightedCount,
                    loadedCount: state.loadedCount,
                  ),
                  const SizedBox(height: 10),
                  // Green highlight rule legend
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.highlightBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.highlightBorder.withValues(alpha: 0.55),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppTheme.highlightAccent,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Active employees with more than 5 completed years are highlighted in green.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.highlightText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Search input
                  TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        bloc.add(EmployeesSearchChanged(value)),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search name, email, position, department...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                bloc.add(const EmployeesSearchCleared());
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: EmployeeFilter.values.map((filter) {
                        final selected = state.filter == filter;
                        final isGreenChip =
                            filter == EmployeeFilter.highlighted;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              filter.label,
                              style: TextStyle(
                                color: selected
                                    ? (isGreenChip
                                        ? AppTheme.highlightText
                                        : AppTheme.primary)
                                    : AppTheme.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            avatar: isGreenChip
                                ? Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: selected
                                        ? AppTheme.highlightAccent
                                        : AppTheme.textMuted,
                                  )
                                : null,
                            selected: selected,
                            selectedColor: isGreenChip
                                ? AppTheme.highlightBadgeBg
                                : AppTheme.primary.withValues(alpha: 0.12),
                            checkmarkColor: isGreenChip
                                ? AppTheme.highlightText
                                : AppTheme.primary,
                            side: BorderSide(
                              color: selected
                                  ? (isGreenChip
                                      ? AppTheme.highlightBorder
                                      : AppTheme.primary)
                                  : AppTheme.cardBorder,
                            ),
                            onSelected: (_) =>
                                bloc.add(EmployeesFilterChanged(filter)),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (state.loadedCount < state.totalCount) ...[
                    const SizedBox(height: 6),
                    Text(
                      '*Counts for Active & 5+ yrs reflect the ${state.loadedCount} of ${state.totalCount} loaded records.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ..._buildListSlivers(context, state),
          const SliverToBoxAdapter(child: SizedBox(height: 92)),
        ],
      ),
    );
  }

  List<Widget> _buildListSlivers(BuildContext context, EmployeeState state) {
    final bloc = context.read<EmployeeBloc>();

    if (state.isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.error != null && state.employees.isEmpty) {
      final err = state.error!;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _ErrorStateView(
            message: err.message,
            statusCode: err.statusCode,
            onRetry: () => bloc.add(const EmployeesRefreshed(showLoader: true)),
          ),
        ),
      ];
    }

    final items = state.visibleEmployees;
    if (items.isEmpty) {
      final hasFilters = state.searchQuery.trim().isNotEmpty ||
          state.filter != EmployeeFilter.all;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyStateView(
            hasFilters: hasFilters,
            onClearFilters: hasFilters
                ? () {
                    _searchController.clear();
                    bloc.add(const EmployeesSearchCleared());
                    bloc.add(const EmployeesFilterChanged(EmployeeFilter.all));
                  }
                : null,
            onAddEmployee: _openCreateForm,
          ),
        ),
      ];
    }

    return [
      if (state.error != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.dangerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.danger.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppTheme.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.error!.message,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.danger,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        bloc.add(const EmployeesRefreshed(showLoader: true)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        sliver: SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final employee = items[index];
            return EmployeeCard(
              employee: employee,
              onTap: () => _openDetail(employee),
            );
          },
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              Text(
                'Showing ${state.loadedCount} of ${state.totalCount} employees',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                ),
              ),
              if (state.hasMore) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: state.isLoadingMore
                      ? null
                      : () => bloc.add(const EmployeesLoadMoreRequested()),
                  icon: state.isLoadingMore
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more_rounded),
                  label: Text(
                    state.isLoadingMore ? 'Loading...' : 'Load more employees',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }
}

class _HealthBadge extends StatelessWidget {
  const _HealthBadge({
    required this.status,
    required this.onTap,
  });

  final HealthStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      HealthStatus.healthy => (AppTheme.highlightAccent, 'Online'),
      HealthStatus.unhealthy => (AppTheme.danger, 'Offline'),
      HealthStatus.checking => (AppTheme.warning, 'Checking'),
      HealthStatus.unknown => (AppTheme.textMuted, 'API'),
    };

    return Tooltip(
      message: 'API status: $label (tap to check)',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.message,
    required this.onRetry,
    this.statusCode,
  });

  final String message;
  final int? statusCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppTheme.dangerBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppTheme.danger,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              statusCode != null
                  ? 'Request failed (HTTP $statusCode)'
                  : 'Unable to load employees',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView({
    required this.hasFilters,
    required this.onAddEmployee,
    this.onClearFilters,
  });

  final bool hasFilters;
  final VoidCallback onAddEmployee;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_outlined,
                color: AppTheme.textMuted,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hasFilters ? 'No matching employees' : 'No employees yet',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilters
                  ? 'Try adjusting your search term or status filter.'
                  : 'Add your first employee to start tracking tenure.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            if (hasFilters && onClearFilters != null)
              OutlinedButton(
                onPressed: onClearFilters,
                child: const Text('Clear filters'),
              )
            else
              FilledButton.icon(
                onPressed: onAddEmployee,
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Add Employee'),
              ),
          ],
        ),
      ),
    );
  }
}
