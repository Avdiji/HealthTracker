/// What went wrong, for errors with a translated text. The exhaustive switch in `exception_mapper.dart` makes sure each
/// one has a text; `args` are its placeholders.
enum ErrorCode {
  // Input
  unrealisticValue,
  valueMissing,
  nameMissing,
  negativeValues,
  gramsNotPositive,
  kcalTargetRange,
  proteinTargetRange,
  burnedMissing,
  exerciseNameMissing,
  exerciseExists,
  workoutNameMissing,
  planNoDay,
  planNoWorkout,
  planWorkoutUnknown,

  // Fields of imported or edited data; the first argument is the path of the field
  fieldEmpty,
  fieldMissing,
  fieldNotNumber,
  fieldOutOfRange,
  fieldNotOneOf,
  fieldNotList,
  fieldNotDate,
  fieldNotTime,
  fieldFixed,
  dishKcalMissing,
  exerciseSetsMissing,

  // Approvals
  nothingSelected,
  recordGone,
  recordChanged,
  noValueLeft,

  // Files
  csvEmpty,
  csvNoBodyValues,
  csvNoWorkouts,
  jsonUnknown,
  jsonInvalid,
  importFormat,
  notABackup,
  backupTooNew,
  fileUnreadable,
  namedFileUnreadable,
  pdfTooLarge,
  fileFormat,
  fileEmpty,
  fileTooLong,

  // AI
  serverUrlMissing,
  serverUrlInvalid,
  keyMissing,
  keyInvalid,
  keyLost,
  providerNotSetUp,
  noAi,
  tooManySteps,
  cancelled,
  answerUnreadable,
  answerUnusable,
  declined,
  timeout,
  unreachable,
  noCredit,
  keyRejected,
  keyForbidden,
  modelUnknown,
  fileTooLargeFor,
  rateLimited,
  providerDown,
  refused,
  cutOff,
  ollamaNoModels,
  ollamaPdf,
  modelNoVision,

  // Dictation
  micDenied,
  speechUnavailable,
  speechLanguage,
  speechOffline,
  speechFailed,

  // Barcode lookup
  offUnreachable,
}

/// Base class of all expected errors.
///
/// [message] is English and technical: it goes to the AI and to logs, never to the screen. The user reads the
/// translation of [code], see `ExceptionMapper`; only errors that nobody but the AI can cause have none.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.args = const []});
  final String message;
  final ErrorCode? code;
  final List<String> args;

  @override
  String toString() => message;
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.code, super.args});
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code, super.args});
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.args});
}

final class AuthException extends AppException {
  const AuthException(super.message, {super.code, super.args});
}

/// A problem reported by the AI provider, or an answer that can't be used.
final class AiException extends AppException {
  const AiException(super.message, {super.code, super.args});
}

/// Dictation is not possible, or stopped working.
final class SpeechException extends AppException {
  const SpeechException(super.message, {super.code, super.args});
}

final class ImportException extends AppException {
  const ImportException(super.message, {super.code, super.args});
}
