/// Base class of all expected, user-facing errors.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class ValidationException extends AppException {
  const ValidationException(super.message);
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

final class NetworkException extends AppException {
  const NetworkException(super.message);
}

final class AuthException extends AppException {
  const AuthException(super.message);
}

/// A problem reported by the AI provider, or an answer that can't be used.
final class AiException extends AppException {
  const AiException(super.message);
}

final class ImportException extends AppException {
  const ImportException(super.message);
}
