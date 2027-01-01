import 'dart:async';
import 'dart:io';

import '../../l10n/l10n.dart';
import '../extensions/num_ext.dart';
import 'app_exception.dart';

/// Central mapping of errors to text for the user, in the current language.
abstract final class ExceptionMapper {
  static String message(Object error) => switch (error) {
    AppException(:final code?, :final args) => _text(code, args).trim(),
    // The message is English, for the AI and logs.
    AppException() || FormatException() => l10n.errInvalidData,
    SocketException() || TimeoutException() => l10n.errNoConnection,
    _ => l10n.errUnknown('$error'),
  };

  static String _text(ErrorCode code, List<String> args) {
    String a([int i = 0]) => args.elementAtOrNull(i) ?? '';
    return switch (code) {
      ErrorCode.unrealisticValue => l10n.errUnrealistic,
      ErrorCode.valueMissing => l10n.errValueMissing,
      ErrorCode.nameMissing => l10n.errNameMissing,
      ErrorCode.negativeValues => l10n.errNegative,
      ErrorCode.gramsNotPositive => l10n.errGrams,
      ErrorCode.kcalTargetRange => l10n.errKcalTarget(800.grouped, 8000.grouped),
      ErrorCode.proteinTargetRange => l10n.errProteinTarget,
      ErrorCode.burnedMissing => l10n.errBurnedMissing,
      ErrorCode.exerciseNameMissing => l10n.errExerciseName,
      ErrorCode.exerciseExists => l10n.errExerciseExists(a()),
      ErrorCode.workoutNameMissing => l10n.errWorkoutName,
      ErrorCode.planNoDay => l10n.errPlanNoDay,
      ErrorCode.planNoWorkout => l10n.errPlanNoWorkout,
      ErrorCode.planWorkoutUnknown => l10n.errPlanWorkoutUnknown(a()),
      ErrorCode.fieldEmpty => l10n.errFieldEmpty(a()),
      ErrorCode.fieldMissing => l10n.errFieldMissing(a()),
      ErrorCode.fieldNotNumber => l10n.errFieldNumber(a()),
      ErrorCode.fieldOutOfRange => l10n.errFieldRange(a()),
      ErrorCode.fieldNotOneOf => l10n.errFieldOneOf(a(), a(1)),
      ErrorCode.fieldNotList => l10n.errFieldList(a()),
      ErrorCode.fieldNotDate => l10n.errFieldDate(a()),
      ErrorCode.fieldNotTime => l10n.errFieldTime(a()),
      ErrorCode.fieldFixed => l10n.errFieldFixed(a()),
      ErrorCode.dishKcalMissing => l10n.errDishKcal(a()),
      ErrorCode.exerciseSetsMissing => l10n.errExerciseSets,
      ErrorCode.nothingSelected => l10n.errNothingSelected,
      ErrorCode.recordGone => l10n.errRecordGone(a()),
      ErrorCode.recordChanged => l10n.errRecordChanged(a()),
      ErrorCode.noValueLeft => l10n.errNoValueLeft,
      ErrorCode.csvEmpty => l10n.errCsvEmpty,
      ErrorCode.csvNoBodyValues => l10n.errCsvNoBody,
      ErrorCode.csvNoWorkouts => l10n.errCsvNoWorkouts,
      ErrorCode.jsonUnknown => l10n.errJsonUnknown,
      ErrorCode.jsonInvalid => l10n.errJsonInvalid,
      ErrorCode.importFormat => l10n.errImportFormat,
      ErrorCode.notABackup => l10n.errNotBackup,
      ErrorCode.backupTooNew => l10n.errBackupNewer,
      ErrorCode.fileUnreadable => l10n.errFileUnreadable,
      ErrorCode.namedFileUnreadable => l10n.errFileNamedUnreadable(a()),
      ErrorCode.pdfTooLarge => l10n.errPdfTooLarge,
      ErrorCode.fileFormat => l10n.errFileFormat(a()),
      ErrorCode.fileEmpty => l10n.errFileEmpty(a()),
      ErrorCode.fileTooLong => l10n.errFileTooLong(a()),
      ErrorCode.serverUrlMissing => l10n.errServerUrlMissing,
      ErrorCode.serverUrlInvalid => l10n.errServerUrlInvalid,
      ErrorCode.keyMissing => l10n.errKeyMissing(a()),
      ErrorCode.keyInvalid => l10n.errKeyInvalid,
      ErrorCode.keyLost => l10n.errKeyLost(a()),
      ErrorCode.providerNotSetUp => l10n.errProviderNotSetUp(a()),
      ErrorCode.noAi => l10n.errNoAi,
      ErrorCode.tooManySteps => l10n.errTooManySteps,
      ErrorCode.cancelled => l10n.errCancelled,
      ErrorCode.answerUnreadable => l10n.errAnswerUnreadable(a()),
      ErrorCode.answerUnusable => l10n.errAnswerUnusable(a()),
      ErrorCode.declined => l10n.errDeclined(a()),
      ErrorCode.timeout => l10n.errTimeout(a()),
      ErrorCode.unreachable => l10n.errUnreachable(a()),
      ErrorCode.noCredit => l10n.errNoCredit(a()),
      ErrorCode.keyRejected => l10n.errKeyRejected(a()),
      ErrorCode.keyForbidden => l10n.errKeyForbidden(a()),
      ErrorCode.modelUnknown => l10n.errModelUnknown(a(), a(1)),
      ErrorCode.fileTooLargeFor => l10n.errFileTooLargeFor(a()),
      ErrorCode.rateLimited => l10n.errRateLimited(a()),
      ErrorCode.providerDown => l10n.errProviderDown(a()),
      ErrorCode.refused => l10n.errRefused(a(), a(1)),
      ErrorCode.cutOff => l10n.errCutOff,
      ErrorCode.ollamaNoModels => l10n.errOllamaNoModels,
      ErrorCode.ollamaPdf => l10n.errOllamaPdf,
      ErrorCode.modelNoVision => l10n.errModelNoVision(a()),
      ErrorCode.micDenied => l10n.errMicDenied,
      ErrorCode.speechUnavailable => l10n.errSpeechUnavailable,
      ErrorCode.speechLanguage => l10n.errSpeechLanguage(l10n.languageName),
      ErrorCode.speechOffline => l10n.errSpeechOffline,
      ErrorCode.speechFailed => l10n.errSpeechFailed,
      ErrorCode.offUnreachable => l10n.errOffUnreachable,
    };
  }
}
