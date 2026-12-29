import '../../../../utils/exceptions/app_exception.dart';
import '../../../approvals/domain/proposal_entity.dart';
import '../../../sessions/domain/session_entity.dart';
import '../../domain/import_kind.dart';
import '../../domain/import_parser.dart';
import 'csv_util.dart';

/// Workout history exported from apps like Strong or Hevy, or any CSV with date, exercise and set columns (F-IM-03).
final class WorkoutLogCsvParser implements ImportParser {
  const WorkoutLogCsvParser();

  static const _date = ['date', 'start_time', 'started_at', 'datum', 'fecha', 'data'];
  static const _workout = [
    'workout_name',
    'title',
    'workout',
    'session',
    'seance',
    'entrainement',
    'entrenamiento',
    'allenamento',
  ];
  static const _exercise = [
    'exercise_name',
    'exercise_title',
    'exercise',
    'ubung',
    'exercice',
    'ejercicio',
    'esercizio',
  ];
  static const _weight = ['weight_kg', 'weight', 'gewicht', 'poids', 'peso', 'kg'];
  static const _reps = ['reps', 'repetitions', 'wiederholungen', 'repeticiones', 'ripetizioni'];
  static const _dist = ['distance_km', 'distance', 'distancia', 'distanza', 'km'];
  static const _secs = ['duration_seconds', 'seconds', 'duration_sec', 'time_sec', 'secondes', 'segundos', 'secondi'];
  static const _setType = ['set_type'];

  @override
  bool canParse(ImportSource s) {
    if (s.extension != 'csv' || s.text == null) return false;
    try {
      final t = CsvTable.parse(s.text!);
      return t.has(_date) && t.has(_exercise) && (t.has(_reps) || t.has(_weight) || t.has(_secs) || t.has(_dist));
    } on Object {
      return false;
    }
  }

  @override
  ParsedImport parse(ImportSource s) {
    final t = CsvTable.parse(s.text!);
    final cDate = t.col(_date), cWorkout = t.col(_workout), cEx = t.col(_exercise);
    final cW = t.col(_weight), cR = t.col(_reps), cD = t.col(_dist), cS = t.col(_secs), cType = t.col(_setType);
    var skipped = 0;

    // key: started_at|workout → session
    final sessions = <String, Map<String, dynamic>>{};
    for (final row in t.rows) {
      final at = CsvTable.date(row, cDate);
      final ex = CsvTable.str(row, cEx);
      if (at == null || ex == null) {
        skipped++;
        continue;
      }
      if (CsvTable.str(row, cType)?.toLowerCase() == 'warmup') continue;
      final name = CsvTable.str(row, cWorkout) ?? Session.defaultName;
      final key = '${at.toIso8601String()}|$name';
      final session = sessions.putIfAbsent(
        key,
        () => {'name': name, 'started_at': at.toIso8601String(), 'exercises': <Map<String, dynamic>>[]},
      );
      final exercises = session['exercises'] as List<Map<String, dynamic>>;
      var e = exercises.where((x) => x['name'] == ex).firstOrNull;
      final weight = CsvTable.num(row, cW);
      final reps = CsvTable.num(row, cR)?.round();
      final dist = CsvTable.num(row, cD);
      final secs = CsvTable.num(row, cS)?.round();
      if (e == null) {
        e = {
          'name': ex,
          'tracking_type': (weight ?? 0) > 0
              ? 'repsWeight'
              : (reps ?? 0) > 0
              ? 'reps'
              : (dist ?? 0) > 0
              ? 'distance'
              : 'time',
          'sets': <Map<String, dynamic>>[],
        };
        exercises.add(e);
      }
      if ((weight ?? 0) == 0 && (reps ?? 0) == 0 && (dist ?? 0) == 0 && (secs ?? 0) == 0) continue;
      (e['sets'] as List<Map<String, dynamic>>).add({
        if ((weight ?? 0) > 0) 'weight_kg': weight,
        if ((reps ?? 0) > 0) 'reps': reps,
        if ((dist ?? 0) > 0) 'distance': dist,
        if ((secs ?? 0) > 0) 'duration_sec': secs,
      });
    }
    if (sessions.isEmpty) {
      throw const ImportException('No workouts found.', code: ErrorCode.csvNoWorkouts);
    }

    for (final s in sessions.values) {
      (s['exercises'] as List<Map<String, dynamic>>).removeWhere((e) => (e['sets'] as List).isEmpty);
    }
    sessions.removeWhere((_, s) => (s['exercises'] as List).isEmpty);
    return ParsedImport(
      kind: ProposalKind.sessionLog,
      payload: {'sessions': sessions.values.toList()},
      format: 'CSV',
      skippedRows: skipped,
      hasPounds: t.has(const ['weight_lbs', 'lbs']),
    );
  }
}
