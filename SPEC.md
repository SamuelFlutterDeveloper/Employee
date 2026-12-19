# Employee Management Mobile App — Specification

## 1. Overview
This Flutter mobile application integrates with the **Laravel 13 Sanctum Employee Management API** using **Dio** (with full debug logging), **BLoC (`flutter_bloc`)**, and **`flutter_secure_storage`**.

**Core Assessment Requirement:**
> Display all employees. Employees who are **active** and have completed **more than 5 years** with the organization must be highlighted in **green**.

## 2. Backend API Contract
Default base URL: `https://advancemedical.co.in/php-api` (override via `--dart-define=EMPLOYEE_API_BASE_URL=...`; on Android emulator for a local server use `http://10.0.2.2:8000`).

| Purpose | Method | Endpoint | Auth | Success |
|---|---|---|---|---|
| Health check | `GET` | `/api/health` | No | `200 OK` |
| Register | `POST` | `/api/auth/register` | No | `201 Created` |
| Login | `POST` | `/api/auth/login` | No | `200 OK` |
| Current user | `GET` | `/api/auth/me` | Bearer | `200 OK` |
| Logout | `POST` | `/api/auth/logout` | Bearer | `200 OK` |
| List employees | `GET` | `/api/employees` | Bearer | `200 OK` |
| Get employee | `GET` | `/api/employees/{id}` | Bearer | `200 OK` |
| Create employee | `POST` | `/api/employees` | Bearer | `201 Created` |
| Update employee | `PATCH` | `/api/employees/{id}` | Bearer | `200 OK` |
| Delete employee | `DELETE` | `/api/employees/{id}` | Bearer | `204 No Content` |

## 3. Authentication Lifecycle (`AuthBloc`)
- On launch, `AuthBloc` reads any stored Sanctum token from `SecureTokenStorage` (`flutter_secure_storage`) and verifies it with `GET /api/auth/me`.
- When unauthenticated, the user sees the polished **`LoginScreen`** (username 3–40 `[a-zA-Z0-9_-]`, password, show/hide toggle, `401`/`429` feedback, live server health pill).
- On successful login (`POST /api/auth/login`), the returned token is stored securely on device and attached as `Authorization: Bearer <token>` on all protected requests.
- On logout (`POST /api/auth/logout`) from the **`UserProfileSheet`** (tapping the user avatar in the AppBar), the token is revoked server-side and deleted locally.
- Any `401` from a protected endpoint automatically triggers `AuthSessionExpired`, clears the local token, and returns to `LoginScreen`.

## 4. Green Highlight Rule
An employee card and detail header are highlighted in emerald **green** when:
```text
employee.highlightEligible == true   (status == "active" && years_of_service > 5)
```
Derived fields (`id`, `years_of_service`, `highlight_eligible`) and unknown fields are never sent on create/update requests.

## 5. Networking & Logging (`Dio`)
- `EmployeeApiService` uses `Dio` with timeouts, JSON headers, and `DioException` → `ApiException` mapping (`400`, `401`, `404`, `405`, `409`, `422`, `429`, `500`).
- `ApiLoggingInterceptor` logs every request URL, headers, query params, payload, response status/headers/body, and errors in debug builds (`kDebugMode`).

## 6. Architecture
```text
lib/
├── main.dart                           # RepositoryProvider + AuthBloc gate + EmployeeBloc
├── core/
│   ├── config/api_config.dart          # Base URL from --dart-define
│   └── theme/app_theme.dart            # Material 3 theme & green highlight tokens
├── models/
│   ├── auth_user.dart                  # AuthUser & AuthSession (Equatable)
│   └── employee.dart                   # Employee, EmployeePayload, PaginationMeta
├── services/
│   ├── api_exception.dart              # Typed API error model (incl. 422 & 429)
│   ├── api_logging_interceptor.dart    # Full Dio debug logger (redacts password)
│   ├── employee_api_service.dart       # Dio REST client (auth + employees CRUD)
│   └── token_storage.dart              # flutter_secure_storage wrapper
├── bloc/
│   ├── auth/                           # AuthBloc, AuthEvent, AuthState
│   ├── employee_bloc.dart              # Employee directory BLoC
│   ├── employee_event.dart
│   └── employee_state.dart
├── widgets/
│   ├── employee_card.dart              # Green highlight card for active 5+ yrs
│   ├── summary_stats_bar.dart          # Total, Active, and 5+ yrs KPI tiles
│   └── user_profile_sheet.dart         # Profile (/api/auth/me) & Log Out sheet
└── screens/
    ├── login_screen.dart               # Modern Sanctum sign-in UI
    ├── employee_list_screen.dart       # Directory, search, filters, pagination
    ├── employee_detail_screen.dart     # Profile, status toggle, edit, delete
    └── employee_form_screen.dart       # Create & edit form with validation
```

## 7. Verification
- `flutter analyze --no-pub`
- `flutter test --no-pub`
