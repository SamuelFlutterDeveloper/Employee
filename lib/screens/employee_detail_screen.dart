import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/employee_bloc.dart';
import '../bloc/employee_event.dart';
import '../core/theme/app_theme.dart';
import '../models/employee.dart';
import '../services/api_exception.dart';
import '../services/employee_api_service.dart';
import 'employee_form_screen.dart';

/// Displays complete details for a single employee with live status toggle,
/// edit, and delete actions.
class EmployeeDetailScreen extends StatefulWidget {
  const EmployeeDetailScreen({super.key, required this.employee});

  final Employee employee;

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> {
  late Employee _employee;
  bool _isRefreshing = false;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
    _refreshFromServer();
  }

  Future<void> _refreshFromServer() async {
    setState(() => _isRefreshing = true);
    try {
      final apiService = context.read<EmployeeApiService>();
      final fresh = await apiService.getEmployeeById(_employee.id);
      if (mounted && !_isUpdating) {
        setState(() => _employee = fresh);
      }
    } catch (_) {
      // Keep showing the passed-in record if background refresh fails.
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _toggleStatus() async {
    setState(() => _isUpdating = true);
    try {
      final apiService = context.read<EmployeeApiService>();
      final bloc = context.read<EmployeeBloc>();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final nextStatus = _employee.isActive
          ? EmployeeStatus.inactive
          : EmployeeStatus.active;
      final updated = await apiService.updateEmployee(
        _employee.id,
        _employee.toPayload(statusOverride: nextStatus),
      );
      if (!mounted) return;
      bloc.add(EmployeeUpdatedLocally(updated));
      navigator.popUntil((route) => route.isFirst);
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              updated.isActive
                  ? '${updated.name} marked as Active.'
                  : '${updated.name} marked as Inactive.',
            ),
            backgroundColor: AppTheme.highlightAccent,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        context.read<AuthBloc>().add(AuthSessionExpired(e.message));
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      setState(() => _isUpdating = false);
      _showSnack(e.message, isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      _showSnack(e.toString(), isError: true);
    }
  }

  Future<void> _openEdit() async {
    final bloc = context.read<EmployeeBloc>();
    await Navigator.of(context).push<Employee>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<EmployeeBloc>.value(
          value: bloc,
          child: EmployeeFormScreen(employee: _employee),
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text(
          'This will permanently delete ${_employee.name} from the database. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isUpdating = true);
    try {
      final apiService = context.read<EmployeeApiService>();
      final bloc = context.read<EmployeeBloc>();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final deletedName = _employee.name;
      await apiService.deleteEmployee(_employee.id);
      if (!mounted) return;
      bloc.add(EmployeeDeletedLocally(_employee.id));
      navigator.popUntil((route) => route.isFirst);
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('$deletedName was deleted.'),
            backgroundColor: AppTheme.primary,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        context.read<AuthBloc>().add(AuthSessionExpired(e.message));
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      setState(() => _isUpdating = false);
      _showSnack(e.message, isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      _showSnack(e.toString(), isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppTheme.danger : AppTheme.primary,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highlighted = _employee.shouldHighlight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Profile'),
        actions: [
          if (_isRefreshing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Refresh',
              onPressed: _refreshFromServer,
              icon: const Icon(Icons.refresh_rounded),
            ),
          IconButton(
            tooltip: 'Edit',
            onPressed: _isUpdating ? null : _openEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: _isUpdating ? null : _confirmDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: colors.danger,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero header card — highlighted in green when active + > 5 years
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: highlighted ? colors.highlightBg : colors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: highlighted ? colors.highlightBorder : colors.cardBorder,
                width: highlighted ? 1.8 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.shadowColor,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: highlighted
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colors.highlightBorder,
                              colors.highlightAccent,
                            ],
                          )
                        : null,
                    color: highlighted
                        ? null
                        : (_employee.isActive
                            ? colors.primary
                            : colors.textMuted),
                    shape: BoxShape.circle,
                    border: highlighted
                        ? Border.all(color: colors.highlightBadgeBg, width: 4)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _employee.initials,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: (!highlighted &&
                              _employee.isActive &&
                              context.isDarkMode)
                          ? const Color(0xFF0B1220)
                          : Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _employee.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: highlighted
                        ? colors.highlightText
                        : colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _employee.position,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: highlighted
                        ? colors.highlightAccent
                        : colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _employee.department,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _Pill(
                      label: _employee.status.label,
                      icon: _employee.isActive
                          ? Icons.check_circle_outline_rounded
                          : Icons.pause_circle_outline_rounded,
                      bgColor: highlighted
                          ? colors.highlightBadgeBg
                          : (_employee.isActive
                              ? colors.activeBg
                              : colors.inactiveBg),
                      fgColor: highlighted
                          ? colors.highlightText
                          : (_employee.isActive
                              ? colors.activeText
                              : colors.inactiveText),
                    ),
                    _Pill(
                      label: '${_employee.tenureLabel} of service',
                      icon: Icons.work_history_outlined,
                      bgColor: highlighted
                          ? colors.highlightBadgeBg.withValues(alpha: 0.6)
                          : colors.surfaceSubtle,
                      fgColor: highlighted
                          ? colors.highlightText
                          : colors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.badge_outlined,
                    label: 'Employee ID',
                    value: '#${_employee.id}',
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email',
                    value: _employee.email,
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.apartment_rounded,
                    label: 'Department',
                    value: _employee.department,
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.calendar_today_rounded,
                    label: 'Employment Date',
                    value: _employee.employmentDate,
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.timeline_rounded,
                    label: 'Completed Years',
                    value:
                        '${_employee.yearsOfService} '
                        '${_employee.yearsOfService == 1 ? 'year' : 'years'}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              // Expanded(
              //   child: OutlinedButton.icon(
              //     onPressed: _isUpdating ? null : _toggleStatus,
              //     icon: _isUpdating
              //         ? const SizedBox(
              //             width: 16,
              //             height: 16,
              //             child: CircularProgressIndicator(strokeWidth: 2),
              //           )
              //         : Icon(
              //             _employee.isActive
              //                 ? Icons.person_off_outlined
              //                 : Icons.person_outline_rounded,
              //             size: 18,
              //           ),
              //     label: Text(
              //       _employee.isActive ? 'Set Inactive' : 'Set Active',
              //     ),
              //   ),
              // ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isUpdating ? null : _openEdit,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit Employee'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fgColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: colors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
