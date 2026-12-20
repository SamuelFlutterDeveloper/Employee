# Employee Management CRM App (Flutter)

A Flutter mobile application for managing employees with a **Management CRM** workflow, built with **Dio**, **BLoC (`flutter_bloc`)**, **`flutter_secure_storage`**, and Material 3 **System / Light / Dark** themes.

See [`SPEC.md`](./SPEC.md) for the full specification.

## Assessment Requirement
Display all employees from the backend API. Employees who are **active** and have completed **more than 5 years** with the organization are highlighted in **green** (both in the list card and on the employee profile screen).

## Features
- **Animated Launch Splash Screen**: Checks for a saved JWT token via `GET /api/management/profile` and routes smoothly to either the **Dashboard** or **Sign In** screen.
- **Management Authentication**:
  - **Create Account** (`POST /api/management/register` — public) → returns to Sign In with username pre-filled and a confirmation banner.
  - **Sign In** (`POST /api/management/login` — public) → stores JWT securely with `flutter_secure_storage`.
  - **Management Profile & Log Out** (`GET /api/management/profile` — Bearer token required) via the avatar button in the dashboard header.
  - Automatic `401` session expiration handling returning the user to Sign In.
- **Employee CRM Dashboard**:
  - Summary KPI cards (`Total`, `Active`, `5+ yrs`).
  - Search by name, email, position, or department.
  - Filter chips (`All`, `Active`, `Inactive`, `5+ yrs`).
  - Pull-to-refresh and pagination.
  - Green-highlighted cards for active employees with more than 5 completed years.
- **Full Employee CRUD** (all pass `Authorization: Bearer <token>`):
  - Create (`POST /api/employees`)
  - View details & refresh (`GET /api/employees/{id}`)
  - Update (`PUT /api/employees/{id}`) — returns straight to the dashboard
  - Delete (`DELETE /api/employees/{id}`) with confirmation dialog — returns straight to the dashboard
  - Calendar-only `employment_date` picker (`showDatePicker`, capped at today)
- **Theme Support**: Defaults to **System** theme with instant switching between **System**, **Light**, and **Dark** from Login, Register, Dashboard AppBar, or Profile sheet.
- **Debug API Logging**: `ApiLoggingInterceptor` logs request URL, headers, query parameters, payload, response status/headers/body, and errors in debug builds (`kDebugMode`).

## API Endpoints
Default Base URL: `https://dev.api.freshcatch.scashews.com`

| Action | Method | Endpoint | Bearer Token |
|---|---|---|---|
| Register management | `POST` | `/api/management/register` | No |
| Login management | `POST` | `/api/management/login` | No |
| Get management profile | `GET` | `/api/management/profile` | Yes |
| List employees | `GET` | `/api/employees` | Yes |
| Get employee by ID | `GET` | `/api/employees/{id}` | Yes |
| Create employee | `POST` | `/api/employees` | Yes |
| Update employee | `PUT` | `/api/employees/{id}` | Yes |
| Delete employee | `DELETE` | `/api/employees/{id}` | Yes |

## Prerequisites
- Flutter SDK `>= 3.9.2`
- Dart SDK `>= 3.9.2`
- Android Studio / Android Emulator, Xcode / iOS Simulator, or a connected device

## Instructions to Run

### 1. Clone and install dependencies
```bash
flutter pub get
```

### 2. Run with the default API base URL
```bash
flutter run
```
Default URL used: `https://dev.api.freshcatch.scashews.com`

### 3. Run with a custom API base URL (optional)
```bash
flutter run --dart-define=EMPLOYEE_API_BASE_URL=https://your-api-domain.example
```

### 4. Sign in & use the app
1. On first launch, the animated splash screen redirects to **Sign In**.
2. Tap **Create Account** to register a management account (`username`, `email`, `password`).
3. Sign in with your username and password.
4. From the **Employees** dashboard:
   - Tap **Add** to create an employee (tap the **Employment Date** field to choose a date from the calendar).
   - Tap any employee card to view details, **Edit**, or **Delete**.
   - Updating or deleting automatically returns you to the updated dashboard.
   - Tap your profile avatar in the top-right corner to view your profile, change theme (**System / Light / Dark**), or **Log Out**.

## Build Commands
```bash
# Android APK
flutter build apk --release

# Android APK with custom API base URL
flutter build apk --release --dart-define=EMPLOYEE_API_BASE_URL=https://your-api-domain.example
```

## Verification & Testing
```bash
flutter analyze --no-pub
flutter test --no-pub
```

## Project Structure
```text
lib/
├── main.dart                           # App entry point, ThemeCubit, AuthBloc gate
├── core/
│   ├── config/api_config.dart          # Base URL configuration (--dart-define)
│   └── theme/
│       ├── app_theme.dart              # Light & Dark Material 3 themes + AppColors
│       └── theme_cubit.dart            # System / Light / Dark theme state
├── models/
│   ├── auth_user.dart                  # AuthUser, AuthSession, RegisterResult
│   └── employee.dart                   # Employee, EmployeePayload, EmployeeListResponse
├── services/
│   ├── api_exception.dart              # HTTP error parsing & friendly messages
│   ├── api_logging_interceptor.dart    # Dio debug logger
│   ├── employee_api_service.dart       # Dio REST client (management + employees)
│   └── token_storage.dart              # Secure JWT persistence (flutter_secure_storage)
├── bloc/
│   ├── auth/                           # AuthBloc, AuthEvent, AuthState
│   ├── employee_bloc.dart              # Employee directory BLoC
│   ├── employee_event.dart             # Employee BLoC events
│   └── employee_state.dart             # Employee BLoC state & filters
├── widgets/
│   ├── employee_card.dart              # Redesigned CRM card with green 5+ yrs styling
│   ├── summary_stats_bar.dart          # Total, Active, and 5+ yrs summary cards
│   └── user_profile_sheet.dart         # Profile, theme switcher, and Log Out sheet
└── screens/
    ├── splash_screen.dart              # Animated splash screen with session check
    ├── login_screen.dart               # Management sign-in screen
    ├── register_screen.dart            # Management registration screen
    ├── employee_list_screen.dart       # Main employee directory dashboard
    ├── employee_detail_screen.dart     # Employee profile with edit & delete
    └── employee_form_screen.dart       # Add / Edit form with calendar date picker
```

## Troubleshooting
- **Network error on Android emulator:** Confirm the device has internet access and that `android.permission.INTERNET` is present in `AndroidManifest.xml`.
- **401 Unauthorized:** Your session token expired or is invalid; sign in again to obtain a fresh JWT token.
- **API Debugging:** Run in debug mode (`flutter run`) and check the console for `API REQUEST`, `API RESPONSE`, and `API ERROR` logs printed by Dio.

## Security Note
In debug builds (`kDebugMode`), `ApiLoggingInterceptor` logs full request URLs, headers (including `Authorization`), payloads, and responses to the local console for troubleshooting. Do **not** share screenshots containing live passwords or JWT tokens. Release builds disable this logging automatically.
