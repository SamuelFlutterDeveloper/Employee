# Employee Management CRM App — Specification

## 1. Overview
This Flutter mobile application is a **Management CRM** for employees, built with **Dio** (with full debug logging), **BLoC (`flutter_bloc`)**, **`flutter_secure_storage`**, and an animated launch **SplashScreen**.

**Core Assessment Requirement:**
> Display all employees. Employees who are **active** and have completed **more than 5 years** with the organization must be highlighted in **green**.

## 2. Backend API Contract
Default base URL: `https://dev.api.freshcatch.scashews.com` (override via `--dart-define=EMPLOYEE_API_BASE_URL=...`).

| Purpose | Method | Endpoint | Auth | Response Envelope |
|---|---|---|---|---|
| Register management | `POST` | `/api/management/register` | No | `{ "success", "message", "management": { id, username, email, isActive } }` |
| Login management | `POST` | `/api/management/login` | No | `{ "success", "message", "token", "management": { id, username, email } }` |
| Get management profile | `GET` | `/api/management/profile` | Bearer | `{ "success", "management": { id, username, email } }` |
| List employees | `GET` | `/api/employees` | Bearer | `{ "success", "count", "employees": [...] }` |
| Get employee | `GET` | `/api/employees/{id}` | Bearer | `{ "success", "employee": { ... } }` |
| Create employee | `POST` | `/api/employees` | Bearer | `{ "success", "message", "employee": { ... } }` |
| Update employee | `PUT` | `/api/employees/{id}` | Bearer | `{ "success", "message", "employee": { ... } }` |
| Delete employee | `DELETE` | `/api/employees/{id}` | Bearer | `200` / `204` |

### Auth Rules
- **Only `/api/management/register` and `/api/management/login`** omit the Bearer token.
- **All `/api/management/profile` and `/api/employees` requests** send `Authorization: Bearer <JWT_TOKEN>`.
- Register does not return a token: after creating an account, the app navigates back to `LoginScreen`, pre-fills the username, and shows a confirmation banner.
- Login stores the JWT in `flutter_secure_storage`; logout deletes the local copy and returns to `LoginScreen`.
- Any `401` on a protected endpoint clears the local token and routes back to `LoginScreen`.

## 3. Employee Rules & Green Highlight
- Employee `id` is a `String` (e.g. `"6b274686355afd8916deeae4"`).
- `employment_date` is returned as ISO 8601 (`"2018-03-12T00:00:00.000Z"`), normalized to `YYYY-MM-DD`, and selected exclusively from a themed calendar picker (`showDatePicker`, capped at today) on both Add and Update forms.
- Derived fields (`id`, `years_of_service`, `highlight_eligible`, `active_and_experienced`) are never sent in requests.
- An employee card and profile header are highlighted in emerald **green** when `highlight_eligible == true || active_and_experienced == true`.

## 4. App Flow
1. **`SplashScreen`** — Animated logo, pulse ring, progress bar while `AuthBloc` checks the saved JWT via `GET /api/management/profile`.
2. **`LoginScreen` / `RegisterScreen`** — If no valid token is saved, sign in or create a management account.
3. **`EmployeeListScreen`** — CRM dashboard with summary KPI tiles (`Total`, `Active`, `5+ yrs`), green highlight legend, search bar, filter chips (`All`, `Active`, `Inactive`, `5+ yrs`), profile sheet (`UserProfileSheet` + Log Out), and FAB to add employees.
4. **`EmployeeDetailScreen`** — Profile view with green hero highlight, live refresh, Activate/Deactivate toggle, Edit, and Delete confirmation.
5. **`EmployeeFormScreen`** — Add / Edit form with calendar-only `employment_date` picker, validation, and server error mapping.

## 5. Verification
```bash
flutter analyze --no-pub
flutter test --no-pub
```
