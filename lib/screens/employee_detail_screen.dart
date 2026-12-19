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
  const EmployeeDetailScreen({
    super.key,
    required this.employee,
  });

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
      if (mounted) {
        setState(() => _employee = fresh);
        context.read<EmployeeBloc>().add(EmployeeUpdatedLocally(fresh));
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
      final nextStatus =
          _employee.isActive ? EmployeeStatus.inactive : EmployeeStatus.active;
      final updated = await apiService.updateEmployee(
        _employee.id,
        {'status': nextStatus.apiValue},
      );
      if (!mounted) return;
      setState(() => _employee = updated);
      context.read<EmployeeBloc>().add(EmployeeUpdatedLocally(updated));
      _showSnack(
        updated.isActive
            ? '${updated.name} marked as Active.'
            : '${updated.name} marked as Inactive.',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        context.read<AuthBloc>().add(AuthSessionExpired(e.message));
        Navigator.of(context).pop();
        return;
      }
      _showSnack(e.message, isError: true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<Employee>(
      MaterialPageRoute(
        builder: (_) => EmployeeFormScreen(employee: _employee),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _employee = updated);
      context.read<EmployeeBloc>().add(EmployeeUpdatedLocally(updated));
      _showSnack('Employee details updated.');
    }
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
      await apiService.deleteEmployee(_employee.id);
      if (!mounted) return;
      bloc.add(EmployeeDeletedLocally(_employee.id));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        context.read<AuthBloc>().add(AuthSessionExpired(e.message));
        Navigator.of(context).pop();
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.danger : AppTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppTheme.danger,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero header card — highlighted in green when active + > 5 years
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: highlighted ? AppTheme.highlightBg : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: highlighted
                    ? AppTheme.highlightBorder
                    : AppTheme.cardBorder,
                width: highlighted ? 1.8 : 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: highlighted
                        ? AppTheme.highlightAccent
                        : (_employee.isActive
                            ? AppTheme.primary
                            : AppTheme.textMuted),
                    shape: BoxShape.circle,
                    border: highlighted
                        ? Border.all(
                            color: AppTheme.highlightBadgeBg,
                            width: 4,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _employee.initials,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
                        ? AppTheme.highlightText
                        : AppTheme.textPrimary,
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
                        ? AppTheme.highlightAccent
                        : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _employee.department,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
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
                          ? AppTheme.highlightBadgeBg
                          : (_employee.isActive
                              ? AppTheme.activeBg
                              : AppTheme.inactiveBg),
                      fgColor: highlighted
                          ? AppTheme.highlightText
                          : (_employee.isActive
                              ? AppTheme.activeText
                              : AppTheme.inactiveText),
                    ),
                    _Pill(
                      label: '${_employee.tenureLabel} of service',
                      icon: Icons.work_history_outlined,
                      bgColor: highlighted
                          ? Colors.white
                          : AppTheme.surfaceBackground,
                      fgColor: highlighted
                          ? AppTheme.highlightText
                          : AppTheme.textSecondary,
                    ),
                  ],
                ),
                if (highlighted) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.highlightAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Highlighted: Active employee with more than 5 years of service',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                  const Text(
                    'Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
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
                    value: '${_employee.yearsOfService} '
                        '${_employee.yearsOfService == 1 ? 'year' : 'years'}',
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.eco_outlined,
                    label: 'Green Highlight Eligible',
                    value: _employee.highlightEligible
                        ? 'Yes (active & > 5 years)'
                        : _employee.isActive
                            ? 'No (needs more than 5 completed years)'
                            : 'No (employee is inactive)',
                    valueColor: _employee.highlightEligible
                        ? AppTheme.highlightText
                        : AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUpdating ? null : _toggleStatus,
                  icon: _isUpdating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _employee.isActive
                              ? Icons.person_off_outlined
                              : Icons.person_outline_rounded,
                          size: 18,
                        ),
                  label: Text(
                    _employee.isActive ? 'Set Inactive' : 'Set Active',
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppTheme.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
