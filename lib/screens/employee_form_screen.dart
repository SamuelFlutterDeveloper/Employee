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

/// Form screen used for both creating (`POST /api/employees`) and editing
/// (`PATCH /api/employees/{id}`) employee records.
///
/// Mirrors all API validation rules client-side and surfaces server-side `422`
/// field-level errors and `409` email conflicts cleanly beneath each field.
class EmployeeFormScreen extends StatefulWidget {
  const EmployeeFormScreen({
    super.key,
    this.employee,
  });

  final Employee? employee;

  bool get isEditing => employee != null;

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _positionController;
  late final TextEditingController _departmentController;
  late final TextEditingController _dateController;
  late EmployeeStatus _status;

  bool _isSubmitting = false;
  String? _formBannerError;
  Map<String, String> _serverFieldErrors = const {};

  static final RegExp _emailRegex = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );
  static final RegExp _dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  @override
  void initState() {
    super.initState();
    final existing = widget.employee;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _positionController = TextEditingController(text: existing?.position ?? '');
    _departmentController =
        TextEditingController(text: existing?.department ?? '');
    _dateController = TextEditingController(
      text: existing?.employmentDate ?? _formatDate(DateTime.now()),
    );
    _status = existing?.status ?? EmployeeStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _clearServerError(String field) {
    if (_serverFieldErrors.containsKey(field)) {
      setState(() {
        final copy = Map<String, String>.from(_serverFieldErrors);
        copy.remove(field);
        _serverFieldErrors = copy;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final parsed = DateTime.tryParse(_dateController.text.trim());
    final initial = (parsed != null && !parsed.isAfter(today)) ? parsed : today;

    final colors = context.appColors;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950, 1, 1),
      lastDate: today,
      helpText: 'Select employment date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: colors.highlightAccent,
                  onPrimary: Colors.white,
                  surface: colors.surface,
                  onSurface: colors.textPrimary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateController.text = _formatDate(picked);
      });
      _clearServerError('employment_date');
    }
  }

  String? _validateRequiredMax(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$label is required.';
    }
    if (trimmed.length > maxLength) {
      return '$label must be at most $maxLength characters.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required.';
    }
    if (trimmed.length > 254) {
      return 'Email must be at most 254 characters.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validateDate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Employment date is required.';
    }
    if (!_dateRegex.hasMatch(trimmed)) {
      return 'Use YYYY-MM-DD format.';
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null || _formatDate(parsed) != trimmed) {
      return 'Enter a valid calendar date (YYYY-MM-DD).';
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (parsed.isAfter(today)) {
      return 'Employment date cannot be in the future.';
    }
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _formBannerError = null;
      _serverFieldErrors = const {};
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final payload = EmployeePayload(
      name: _nameController.text,
      email: _emailController.text,
      position: _positionController.text,
      department: _departmentController.text,
      employmentDate: _dateController.text,
      status: _status,
    );

    setState(() => _isSubmitting = true);
    try {
      final apiService = context.read<EmployeeApiService>();
      final bloc = context.read<EmployeeBloc>();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      if (widget.isEditing) {
        final updated =
            await apiService.updateEmployee(widget.employee!.id, payload);
        if (!mounted) return;
        bloc.add(EmployeeUpdatedLocally(updated));
        navigator.popUntil((route) => route.isFirst);
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('${updated.name} was updated.'),
              backgroundColor: AppTheme.highlightAccent,
            ),
          );
      } else {
        final created = await apiService.createEmployee(payload);
        if (!mounted) return;
        bloc.add(const EmployeesRefreshed());
        navigator.popUntil((route) => route.isFirst);
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('${created.name} added to the directory.'),
              backgroundColor: AppTheme.highlightAccent,
            ),
          );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        context.read<AuthBloc>().add(AuthSessionExpired(e.message));
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      setState(() {
        _formBannerError = e.message;
        _serverFieldErrors = e.isConflict
            ? {'email': e.message}
            : e.fieldErrors;
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEditing = widget.isEditing;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Employee' : 'Add Employee'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_formBannerError != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.danger.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: colors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formBannerError!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Employee Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 120,
                      onChanged: (_) => _clearServerError('name'),
                      decoration: InputDecoration(
                        labelText: 'Full Name *',
                        hintText: 'e.g. Ava Patel',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        errorText: _serverFieldErrors['name'],
                        counterText: '',
                      ),
                      validator: (v) => _validateRequiredMax(v, 'Name', 120),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      maxLength: 254,
                      onChanged: (_) => _clearServerError('email'),
                      decoration: InputDecoration(
                        labelText: 'Email Address *',
                        hintText: 'e.g. ava.patel@example.com',
                        prefixIcon: const Icon(Icons.mail_outline_rounded),
                        errorText: _serverFieldErrors['email'],
                        counterText: '',
                      ),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _positionController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 120,
                      onChanged: (_) => _clearServerError('position'),
                      decoration: InputDecoration(
                        labelText: 'Position *',
                        hintText: 'e.g. Engineering Manager',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        errorText: _serverFieldErrors['position'],
                        counterText: '',
                      ),
                      validator: (v) =>
                          _validateRequiredMax(v, 'Position', 120),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _departmentController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 120,
                      onChanged: (_) => _clearServerError('department'),
                      decoration: InputDecoration(
                        labelText: 'Department *',
                        hintText: 'e.g. Engineering',
                        prefixIcon: const Icon(Icons.apartment_rounded),
                        errorText: _serverFieldErrors['department'],
                        counterText: '',
                      ),
                      validator: (v) =>
                          _validateRequiredMax(v, 'Department', 120),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _isSubmitting ? null : _pickDate,
                      decoration: InputDecoration(
                        labelText: 'Employment Date *',
                        hintText: 'Tap to pick date (YYYY-MM-DD)',
                        helperText: 'Tap field to select from calendar',
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Open calendar',
                          onPressed: _isSubmitting ? null : _pickDate,
                          icon: const Icon(Icons.date_range_rounded),
                        ),
                        errorText: _serverFieldErrors['employment_date'],
                      ),
                      validator: _validateDate,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Status *',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<EmployeeStatus>(
                      segments: const [
                        ButtonSegment<EmployeeStatus>(
                          value: EmployeeStatus.active,
                          label: Text('Active'),
                          icon: Icon(Icons.check_circle_outline_rounded),
                        ),
                        ButtonSegment<EmployeeStatus>(
                          value: EmployeeStatus.inactive,
                          label: Text('Inactive'),
                          icon: Icon(Icons.pause_circle_outline_rounded),
                        ),
                      ],
                      selected: {_status},
                      onSelectionChanged: (selection) {
                        setState(() => _status = selection.first);
                        _clearServerError('status');
                      },
                    ),
                    if (_serverFieldErrors['status'] != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _serverFieldErrors['status']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.danger,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isEditing
                          ? Icons.save_rounded
                          : Icons.person_add_rounded,
                    ),
              label: Text(
                isEditing ? 'Save Changes' : 'Create Employee',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
