import '../../sessions/domain/set_log_entity.dart';
import 'progress_point_entity.dart';

final class PersonalRecord {
  const PersonalRecord({required this.set, required this.at, required this.sessionName});
  final SetLog set;
  final DateTime at;
  final String sessionName;

  Map<String, dynamic> toJson() => {
    'date': at.toIso8601String().substring(0, 10),
    'session': sessionName,
    ...set.toJson(),
  };
}

/// Per-exercise overview line: best set in range and the change since the range started.
final class ExerciseTrend {
  const ExerciseTrend({
    required this.exerciseId,
    required this.name,
    required this.best,
    required this.bestAt,
    required this.change,
    this.points = const [],
    this.prIndices = const {},
  });

  final int exerciseId;
  final String name;
  final SetLog best;
  final DateTime bestAt;

  /// Change of the main value (kg, reps, seconds, distance) from the first to the best session in range.
  final double change;

  /// Best main value per session, oldest first.
  final List<ProgressPoint> points;

  /// Indices of [points] whose session set a personal record.
  final Set<int> prIndices;
}
