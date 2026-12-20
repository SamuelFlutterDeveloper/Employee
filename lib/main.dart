import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/employee_bloc.dart';
import 'bloc/employee_event.dart';
import 'core/config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'screens/employee_list_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/employee_api_service.dart';
import 'services/token_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EmployeeManagementApp());
}

class EmployeeManagementApp extends StatefulWidget {
  const EmployeeManagementApp({
    super.key,
    this.apiService,
    this.tokenStorage,
    this.splashDuration = const Duration(milliseconds: 1600),
  });

  /// Optional injected [EmployeeApiService] for testing.
  final EmployeeApiService? apiService;

  /// Optional injected [TokenStorage] for testing.
  final TokenStorage? tokenStorage;

  /// Duration of the launch splash screen animation.
  final Duration splashDuration;

  @override
  State<EmployeeManagementApp> createState() => _EmployeeManagementAppState();
}

class _EmployeeManagementAppState extends State<EmployeeManagementApp> {
  EmployeeApiService? _ownedApiService;
  late final EmployeeApiService _apiService;
  late final TokenStorage _tokenStorage;

  @override
  void initState() {
    super.initState();
    if (widget.apiService != null) {
      _apiService = widget.apiService!;
    } else {
      _ownedApiService = EmployeeApiService(
        config: ApiConfig.fromEnvironment(),
      );
      _apiService = _ownedApiService!;
    }
    _tokenStorage = widget.tokenStorage ?? SecureTokenStorage();
  }

  @override
  void dispose() {
    _ownedApiService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        BlocProvider<AuthBloc>(
          create: (_) =>
              AuthBloc(apiService: _apiService, tokenStorage: _tokenStorage)
                ..add(const AuthCheckRequested()),
        ),
      ],
      child: RepositoryProvider<EmployeeApiService>.value(
        value: _apiService,
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Employee Directory',
              debugShowCheckedModeBanner: false,
              themeMode: themeMode,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              home: _AuthGate(splashDuration: widget.splashDuration),
            );
          },
        ),
      ),
    );
  }
}

/// Coordinates the animated [SplashScreen] with [AuthBloc]'s token check and
/// smoothly transitions to either the dashboard or the login screen once both
/// complete.
class _AuthGate extends StatefulWidget {
  const _AuthGate({required this.splashDuration});

  final Duration splashDuration;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _splashDone = false;

  void _handleSplashFinished() {
    if (!_splashDone && mounted) {
      setState(() => _splashDone = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, authState) {
        final showSplash =
            !_splashDone || authState.status == AuthStatus.unknown;

        final Widget child;
        if (showSplash) {
          final statusText = switch (authState.status) {
            AuthStatus.unknown => 'Checking saved session...',
            AuthStatus.authenticated => 'Opening dashboard...',
            AuthStatus.unauthenticated => 'Redirecting to sign in...',
          };
          child = SplashScreen(
            key: const ValueKey('splash'),
            statusText: statusText,
            duration: widget.splashDuration,
            onAnimationComplete: _handleSplashFinished,
          );
        } else if (authState.status == AuthStatus.authenticated) {
          child = BlocProvider<EmployeeBloc>(
            key: ValueKey('dashboard_${authState.user?.id}'),
            create: (ctx) =>
                EmployeeBloc(apiService: ctx.read<EmployeeApiService>())
                  ..add(const EmployeesStarted()),
            child: const EmployeeListScreen(),
          );
        } else {
          child = const LoginScreen(key: ValueKey('login'));
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (widget, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
                child: widget,
              ),
            );
          },
          child: child,
        );
      },
    );
  }
}
