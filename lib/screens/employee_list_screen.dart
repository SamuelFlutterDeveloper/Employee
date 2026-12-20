import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/employee_bloc.dart';
import '../bloc/employee_event.dart';
import '../bloc/employee_state.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../models/employee.dart';
import '../widgets/employee_card.dart';
import '../widgets/summary_stats_bar.dart';
import '../widgets/user_profile_sheet.dart';
import 'employee_detail_screen.dart';
import 'employee_form_screen.dart';

/// Main employee directory dashboard powered by [EmployeeBloc] with full
/// System / Light / Dark theme support.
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
    final bloc = context.read<EmployeeBloc>();
    await Navigator.of(context).push<Employee>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<EmployeeBloc>.value(
          value: bloc,
          child: const EmployeeFormScreen(),
        ),
      ),
    );
  }

  Future<void> _openDetail(Employee employee) async {
    final bloc = context.read<EmployeeBloc>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<EmployeeBloc>.value(
          value: bloc,
          child: EmployeeDetailScreen(employee: employee),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final authUser = context.select((AuthBloc bloc) => bloc.state.user);
    final themeMode = context.watch<ThemeCubit>().state;
    final themeIcon = switch (themeMode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
    };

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
                        ? 'Hi, ${authUser.displayName}'
                        : 'Employee Directory',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Theme: ${themeMode.name}',
                  onPressed: () => context.read<ThemeCubit>().cycle(),
                  icon: Icon(themeIcon),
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
                        message: '${authUser.displayName} (${authUser.email})',
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: colors.highlightAccent,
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
    final colors = context.appColors;
    final bloc = context.read<EmployeeBloc>();

    return RefreshIndicator(
      color: colors.highlightAccent,
      onRefresh: () async {
        final future = bloc.stream.firstWhere((s) => !s.isLoading);
        bloc.add(const EmployeesRefreshed());
        await future;
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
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
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        bloc.add(EmployeesSearchChanged(value)),
                    textInputAction: TextInputAction.search,
                    style: TextStyle(color: colors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search name, email, position, department...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colors.textMuted,
                      ),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                bloc.add(const EmployeesSearchCleared());
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                color: colors.textMuted,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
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
                                        ? colors.highlightText
                                        : colors.primary)
                                    : colors.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            avatar: isGreenChip
                                ? Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: selected
                                        ? colors.highlightAccent
                                        : colors.textMuted,
                                  )
                                : null,
                            selected: selected,
                            selectedColor: isGreenChip
                                ? colors.highlightBadgeBg
                                : colors.primary.withValues(alpha: 0.14),
                            checkmarkColor: isGreenChip
                                ? colors.highlightText
                                : colors.primary,
                            side: BorderSide(
                              color: selected
                                  ? (isGreenChip
                                      ? colors.highlightBorder
                                      : colors.primary)
                                  : colors.cardBorder,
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
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ..._buildListSlivers(context, state),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  List<Widget> _buildListSlivers(BuildContext context, EmployeeState state) {
    final colors = context.appColors;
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
                color: colors.dangerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.danger.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: colors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.error!.message,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.danger,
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
          separatorBuilder: (_, __) => const SizedBox(height: 12),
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              Text(
                'Showing ${state.loadedCount} of ${state.totalCount} employees',
                style: TextStyle(
                  fontSize: 12.5,
                  color: colors.textMuted,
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
    final colors = context.appColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colors.dangerBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: colors.danger,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              statusCode != null
                  ? 'Request failed (HTTP $statusCode)'
                  : 'Unable to load employees',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: colors.textSecondary,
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
    final colors = context.appColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: colors.cardBorder),
              ),
              child: Icon(
                Icons.groups_outlined,
                color: colors.textMuted,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hasFilters ? 'No matching employees' : 'No employees yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilters
                  ? 'Try adjusting your search term or status filter.'
                  : 'Add your first employee to start tracking tenure.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: colors.textSecondary,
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
