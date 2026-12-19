import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../core/theme/app_theme.dart';

/// Clean, modern Material 3 registration screen matching `POST /api/auth/register`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9_-]{3,40}$');
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required.';
    }
    if (trimmed.length > 120) {
      return 'Full name must be at most 120 characters.';
    }
    return null;
  }

  String? _validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Username is required.';
    }
    if (trimmed.length < 3 || trimmed.length > 40) {
      return 'Username must be between 3 and 40 characters.';
    }
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Use only letters, numbers, dashes, or underscores.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (trimmed.length > 254) {
      return 'Email address must be at most 254 characters.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < 12) {
      return 'Password must be at least 12 characters.';
    }
    if (value.length > 255) {
      return 'Password must be at most 255 characters.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            name: _nameController.text.trim(),
            username: _usernameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          ),
        );
  }

  void _backToLogin() {
    context.read<AuthBloc>().add(const AuthErrorCleared());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceBackground,
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.status != current.status && current.isAuthenticated,
        listener: (context, state) {
          // Pop back to root so _AuthGate cross-fades cleanly to the dashboard.
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        builder: (context, state) {
          final isSubmitting = state.isSubmitting;
          final passwordLength = _passwordController.text.length;
          final meetsMinLength = passwordLength >= 12;

          return Stack(
            children: [
              // Matching navy-to-emerald hero backdrop
              Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primary,
                      Color(0xFF155E63),
                      AppTheme.highlightAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    // Back navigation bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back to sign in',
                            onPressed: isSubmitting ? null : _backToLogin,
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Create Account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Set up your account to access the employee directory',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Elevated registration card
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border:
                                        Border.all(color: AppTheme.cardBorder),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primary
                                            .withValues(alpha: 0.08),
                                        blurRadius: 28,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (state.errorMessage != null) ...[
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: AppTheme.dangerBg,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: AppTheme.danger
                                                    .withValues(alpha: 0.35),
                                              ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Icon(
                                                  Icons.error_outline_rounded,
                                                  size: 19,
                                                  color: AppTheme.danger,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    state.errorMessage!,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppTheme.danger,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                        ],

                                        TextFormField(
                                          controller: _nameController,
                                          enabled: !isSubmitting,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          maxLength: 120,
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (_) =>
                                              _usernameFocus.requestFocus(),
                                          decoration: InputDecoration(
                                            labelText: 'Full Name',
                                            hintText: 'e.g. Ava Patel',
                                            prefixIcon: const Icon(
                                              Icons.badge_outlined,
                                            ),
                                            counterText: '',
                                            errorText:
                                                state.fieldErrors['name'],
                                          ),
                                          validator: _validateName,
                                        ),
                                        const SizedBox(height: 14),

                                        TextFormField(
                                          controller: _usernameController,
                                          focusNode: _usernameFocus,
                                          enabled: !isSubmitting,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          maxLength: 40,
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (_) =>
                                              _emailFocus.requestFocus(),
                                          decoration: InputDecoration(
                                            labelText: 'Username',
                                            hintText: 'e.g. ava-patel',
                                            helperText:
                                                '3–40 letters, numbers, - or _',
                                            prefixIcon: const Icon(
                                              Icons.person_outline_rounded,
                                            ),
                                            counterText: '',
                                            errorText:
                                                state.fieldErrors['username'],
                                          ),
                                          validator: _validateUsername,
                                        ),
                                        const SizedBox(height: 14),

                                        TextFormField(
                                          controller: _emailController,
                                          focusNode: _emailFocus,
                                          enabled: !isSubmitting,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          autocorrect: false,
                                          maxLength: 254,
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (_) =>
                                              _passwordFocus.requestFocus(),
                                          decoration: InputDecoration(
                                            labelText: 'Email Address',
                                            hintText: 'e.g. ava@example.com',
                                            prefixIcon: const Icon(
                                              Icons.mail_outline_rounded,
                                            ),
                                            counterText: '',
                                            errorText:
                                                state.fieldErrors['email'],
                                          ),
                                          validator: _validateEmail,
                                        ),
                                        const SizedBox(height: 14),

                                        TextFormField(
                                          controller: _passwordController,
                                          focusNode: _passwordFocus,
                                          enabled: !isSubmitting,
                                          obscureText: _obscurePassword,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          maxLength: 255,
                                          onChanged: (_) => setState(() {}),
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (_) =>
                                              _confirmPasswordFocus
                                                  .requestFocus(),
                                          decoration: InputDecoration(
                                            labelText: 'Password',
                                            hintText: 'At least 12 characters',
                                            prefixIcon: const Icon(
                                              Icons.lock_outline_rounded,
                                            ),
                                            counterText: '',
                                            suffixIcon: IconButton(
                                              tooltip: _obscurePassword
                                                  ? 'Show password'
                                                  : 'Hide password',
                                              onPressed: () => setState(
                                                () => _obscurePassword =
                                                    !_obscurePassword,
                                              ),
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                              ),
                                            ),
                                            errorText:
                                                state.fieldErrors['password'],
                                          ),
                                          validator: _validatePassword,
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              meetsMinLength
                                                  ? Icons.check_circle_rounded
                                                  : Icons.info_outline_rounded,
                                              size: 14,
                                              color: meetsMinLength
                                                  ? AppTheme.highlightAccent
                                                  : AppTheme.textMuted,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              meetsMinLength
                                                  ? 'Meets 12-character minimum'
                                                  : '$passwordLength / 12 characters minimum',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w500,
                                                color: meetsMinLength
                                                    ? AppTheme.highlightText
                                                    : AppTheme.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),

                                        TextFormField(
                                          controller:
                                              _confirmPasswordController,
                                          focusNode: _confirmPasswordFocus,
                                          enabled: !isSubmitting,
                                          obscureText: _obscureConfirmPassword,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          maxLength: 255,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) => _submit(),
                                          decoration: InputDecoration(
                                            labelText: 'Confirm Password',
                                            hintText: 'Re-enter your password',
                                            prefixIcon: const Icon(
                                              Icons.lock_reset_rounded,
                                            ),
                                            counterText: '',
                                            suffixIcon: IconButton(
                                              tooltip: _obscureConfirmPassword
                                                  ? 'Show password'
                                                  : 'Hide password',
                                              onPressed: () => setState(
                                                () => _obscureConfirmPassword =
                                                    !_obscureConfirmPassword,
                                              ),
                                              icon: Icon(
                                                _obscureConfirmPassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                          validator: _validateConfirmPassword,
                                        ),
                                        const SizedBox(height: 22),

                                        SizedBox(
                                          height: 50,
                                          child: FilledButton(
                                            onPressed:
                                                isSubmitting ? null : _submit,
                                            style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  AppTheme.highlightAccent,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            child: isSubmitting
                                                ? const SizedBox(
                                                    width: 22,
                                                    height: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2.4,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : const Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        'Create Account',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Icon(
                                                        Icons
                                                            .person_add_rounded,
                                                        size: 20,
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Already have an account?',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed:
                                          isSubmitting ? null : _backToLogin,
                                      child: const Text(
                                        'Sign In',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.highlightAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
