import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';

/// Clean, modern Material 3 registration screen matching
/// `POST /api/management/register`, with guaranteed high-contrast hero text
/// and full System / Light / Dark theme support.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Username is required.';
    if (trimmed.length < 3 || trimmed.length > 40) {
      return 'Username must be between 3 and 40 characters.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email address is required.';
    if (trimmed.length > 254) {
      return 'Email address must be at most 254 characters.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            username: _usernameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _backToLogin() {
    context.read<AuthBloc>().add(const AuthErrorCleared());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final themeMode = context.watch<ThemeCubit>().state;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.successMessage != current.successMessage &&
            current.successMessage != null,
        listener: (context, state) {
          Navigator.of(context).pop();
        },
        builder: (context, state) {
          final isSubmitting = state.isSubmitting;
          final (themeIcon, themeLabel) = switch (themeMode) {
            ThemeMode.system => (Icons.brightness_auto_rounded, 'System'),
            ThemeMode.light => (Icons.light_mode_rounded, 'Light'),
            ThemeMode.dark => (Icons.dark_mode_rounded, 'Dark'),
          };

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Full-width gradient hero containing title & subtitle directly
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primary,
                        AppTheme.heroMid,
                        AppTheme.highlightAccent,
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(34),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 20, 56),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                tooltip: 'Back to sign in',
                                onPressed: isSubmitting ? null : _backToLogin,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              Tooltip(
                                message: 'Theme: $themeLabel (tap to switch)',
                                child: InkWell(
                                  onTap: () =>
                                      context.read<ThemeCubit>().cycle(),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.28),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          themeIcon,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          themeLabel,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Column(
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.35),
                                      width: 1.6,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.manage_accounts_rounded,
                                    size: 36,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Create Account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Register a management account to get started',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Elevated card overlapping smoothly over hero curve
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: colors.cardBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.shadowColor,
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
                                    Text(
                                      'Account details',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Choose your username, email, and password.',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 20),

                                    if (state.errorMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: colors.dangerBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: colors.danger
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.error_outline_rounded,
                                              size: 19,
                                              color: colors.danger,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                state.errorMessage!,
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

                                    TextFormField(
                                      controller: _usernameController,
                                      enabled: !isSubmitting,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      maxLength: 40,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) =>
                                          _emailFocus.requestFocus(),
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: 'Username',
                                        hintText: 'e.g. interviewer',
                                        prefixIcon: Icon(
                                          Icons.person_outline_rounded,
                                          color: colors.textMuted,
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
                                      keyboardType: TextInputType.emailAddress,
                                      autocorrect: false,
                                      maxLength: 254,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (_) =>
                                          _passwordFocus.requestFocus(),
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: 'Email Address',
                                        hintText: 'e.g. interviewer@example.com',
                                        prefixIcon: Icon(
                                          Icons.mail_outline_rounded,
                                          color: colors.textMuted,
                                        ),
                                        counterText: '',
                                        errorText: state.fieldErrors['email'],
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
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: 'Password',
                                        hintText: 'Create a strong password',
                                        prefixIcon: Icon(
                                          Icons.lock_outline_rounded,
                                          color: colors.textMuted,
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
                                            color: colors.textMuted,
                                          ),
                                        ),
                                        errorText:
                                            state.fieldErrors['password'],
                                      ),
                                      validator: _validatePassword,
                                    ),
                                    const SizedBox(height: 22),
                                    SizedBox(
                                      height: 52,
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
                                                    MainAxisAlignment.center,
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
                                                    Icons.person_add_rounded,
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
                                Text(
                                  'Already have an account?',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                TextButton(
                                  onPressed:
                                      isSubmitting ? null : _backToLogin,
                                  child: Text(
                                    'Sign In',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.highlightAccent,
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
          );
        },
      ),
    );
  }
}
