/// Configuration for connecting to the Management & Employee CRM API.
///
/// Defaults to `https://dev.api.freshcatch.scashews.com`.
/// Override at build/run time using `--dart-define`:
/// ```bash
/// flutter run --dart-define=EMPLOYEE_API_BASE_URL=https://api.example.com
/// ```
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
  });

  static const String defaultBaseUrl = 'https://dev.api.freshcatch.scashews.com';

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
  /// either `https://host` or `https://host/api` works.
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
