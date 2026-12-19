/// Configuration for connecting to the Employee Management Laravel API.
///
/// Defaults to `https://advancemedical.co.in/php-api`.
/// Override at build/run time using `--dart-define`:
/// ```bash
/// # Android emulator talking to local Laravel server:
/// flutter run --dart-define=EMPLOYEE_API_BASE_URL=http://10.0.2.2:8000
///
/// # Custom HTTPS server:
/// flutter run --dart-define=EMPLOYEE_API_BASE_URL=https://api.example.com
/// ```
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
  });

  static const String defaultBaseUrl = 'https://advancemedical.co.in/php-api';

  static const String envBaseUrl = String.fromEnvironment(
    'EMPLOYEE_API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  factory ApiConfig.fromEnvironment() {
    return ApiConfig(
      baseUrl: normalizeBaseUrl(envBaseUrl),
    );
  }

  final String baseUrl;

  String get normalizedBaseUrl => normalizeBaseUrl(baseUrl);

  /// Removes trailing slashes and an optional trailing `/api` segment so
  /// either `http://localhost:8000` or `http://localhost:8000/api` works.
  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (trimmed.toLowerCase().endsWith('/api')) {
      trimmed = trimmed.substring(0, trimmed.length - 4);
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed.isEmpty ? defaultBaseUrl : trimmed;
  }
}
