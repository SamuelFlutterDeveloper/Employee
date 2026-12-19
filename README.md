# Employee Management App (Flutter)

A Flutter mobile frontend integrated with the **Laravel 13 Sanctum Employee Management API**, built with **Dio** (full debug API logging), **BLoC (`flutter_bloc`)**, and **`flutter_secure_storage`**.

See [`SPEC.md`](./SPEC.md) for the full specification and architecture.

## Features
- **Authentication**: Animated launch splash screen checking saved sessions (`GET /api/auth/me`), **Sign-In** (`POST /api/auth/login`), **Create Account** (`POST /api/auth/register`), secure token storage (`flutter_secure_storage`), profile sheet with **Log Out** (`POST /api/auth/logout`), and automatic `401` session-expiry handling.
- **Green Highlight Rule**: Active employees with **more than 5 completed years** (`highlight_eligible: true`) are highlighted in emerald green on both the directory cards and profile screen.
- **Search, Filter & Pagination**: Debounced search (`q`), status filters (`Active` / `Inactive`), quick `5+ yrs` highlight chip, pull-to-refresh, and pagination.
- **Full CRUD**: View profile & live refresh, create (`POST`), partial edit (`PATCH`), one-tap Activate/Deactivate toggle, and delete with confirmation (`DELETE`).
- **Dio Logging Interceptor**: Logs every API **URL**, **headers**, **query params**, **request payload**, **response status/headers/body**, and **errors** in the debug console.
- **BLoC State Management**: Separate `AuthBloc` and `EmployeeBloc` with immutable `Equatable` states.

## Quick Start

### 1. Start the Laravel API & create a user
In your `laravel-api` backend folder:
```bash
php artisan serve
php artisan app:create-api-user
```

### 2. Install Flutter dependencies
```bash
flutter pub get
```

### 3. Run the app
- **Default server (`https://advancemedical.co.in/php-api`):**
  ```bash
  flutter run
  ```
- **Local Laravel server (Android Emulator):**
  ```bash
  flutter run --dart-define=EMPLOYEE_API_BASE_URL=http://10.0.2.2:8000
  ```
- **Local Laravel server (Desktop / iOS Simulator / Web):**
  ```bash
  flutter run --dart-define=EMPLOYEE_API_BASE_URL=http://localhost:8000
  ```

## Verification
```bash
flutter analyze --no-pub
flutter test --no-pub
```

## Security Note
In debug mode, `ApiLoggingInterceptor` logs raw request headers (including `Authorization`) and payloads (including passwords) to the console for troubleshooting. Do **not** share screenshots containing real passwords or live Bearer tokens. Use HTTPS in production.
