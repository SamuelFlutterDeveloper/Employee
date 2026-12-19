/// Represents a structured error returned by the Employee Management API or
/// a network/client failure while communicating with it.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 422;
  bool get isRateLimited => statusCode == 429;
  bool get isServerMisconfigured => statusCode == 503;

  /// Builds an [ApiException] from a parsed JSON error response body matching:
  /// `{ "error": { "message": "...", "details": { ... } | null } }`.
  factory ApiException.fromResponseBody({
    required int statusCode,
    Map<String, dynamic>? json,
  }) {
    final errorObject = json?['error'];
    String message = defaultMessageForStatus(statusCode);
    final fieldErrors = <String, String>{};

    if (errorObject is Map<String, dynamic>) {
      final rawMessage = errorObject['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage.trim();
      }
      final details = errorObject['details'];
      if (details is Map<String, dynamic>) {
        details.forEach((key, value) {
          if (value is String && value.trim().isNotEmpty) {
            fieldErrors[key] = value.trim();
          } else if (value != null) {
            fieldErrors[key] = value.toString();
          }
        });
      }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  static String defaultMessageForStatus(int statusCode) {
    return switch (statusCode) {
      400 => 'The request payload could not be understood by the server.',
      401 => 'Invalid credentials or session expired. Please sign in again.',
      404 => 'The requested employee or API endpoint was not found.',
      405 => 'This operation is not allowed on the selected endpoint.',
      409 => 'An employee with this email address already exists.',
      422 => 'Please check the highlighted fields and try again.',
      429 => 'Too many login attempts. Please wait a moment and try again.',
      503 => 'Server API configuration is incomplete (HTTP 503).',
      >= 500 => 'A server error occurred. Please try again later.',
      _ => 'Request failed with status $statusCode.',
    };
  }

  @override
  String toString() => message;
}
