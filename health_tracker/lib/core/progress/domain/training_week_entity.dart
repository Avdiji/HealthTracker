import '../../exercises/domain/exercise_entity.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/set_log_entity.dart';

enum TrainingMetric {
  sets('Sets'),
  volume('Volume'),
  energy('Burned');

  const TrainingMetric(this.label);
  final String label;
}

/// Finished workouts and manual activities of one calendar week (Monday first), for the history chart.
final class TrainingWeek {
  const TrainingWeek({required this.monday, required this.sessions, required this.activities});
  final DateTime monday;
  final List<Session> sessions;
  final List<ActivityEntry> activities;

  bool get isEmpty => sessions.isEmpty && activities.isEmpty;

  /// Workouts per weekday, Monday first.
  List<int> get workoutsPerDay => [for (var d = 1; d <= 7; d++) sessions.where((s) => s.startedAt.weekday == d).length];

  /// Burned kcal per weekday, workouts and activities together, Monday first.
  List<double> get kcalPerDay => [
    for (var d = 1; d <= 7; d++)
      sessions.where((s) => s.startedAt.weekday == d).fold(0.0, (a, s) => a + (s.kcalBurned ?? 0)) +
          activities.where((x) => x.day.weekday == d).fold(0.0, (a, x) => a + x.kcal),
  ];

  double total(TrainingMetric metric) => switch (metric) {
    TrainingMetric.energy => kcalPerDay.fold(0, (a, v) => a + v),
    _ => sessions.expand((s) => s.sets).fold(0, (a, x) => a + _value(metric, x)),
  };

  /// Sets or volume by category ([categories] is by exercise id), in the order of [ExerciseCategory]. Energy isn't
  /// known per exercise and has no split.
  List<(ExerciseCategory, double)> split(TrainingMetric metric, Map<int, ExerciseCategory> categories) {
    final sums = <ExerciseCategory, double>{};
    for (final x in sessions.expand((s) => s.sets)) {
      final k = categories[x.exerciseId] ?? ExerciseCategory.other;
      sums[k] = (sums[k] ?? 0) + _value(metric, x);
    }
    return [
      for (final k in ExerciseCategory.values)
        if ((sums[k] ?? 0) > 0) (k, sums[k]!),
    ];
  }

  static double _value(TrainingMetric metric, SetLog x) => switch (metric) {
    TrainingMetric.sets => 1,
    TrainingMetric.volume => x.volume,
    TrainingMetric.energy => 0,
  };
}

DateTime mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - d.weekday + 1);

/// [count] weeks up to the one of [until], oldest first, empty weeks included.
List<TrainingWeek> trainingWeeks(
  Iterable<Session> sessions,
  Iterable<ActivityEntry> activities, {
  required DateTime until,
  required int count,
}) {
  final last = mondayOf(until);
  return [
    for (var i = count - 1; i >= 0; i--)
      if (DateTime(last.year, last.month, last.day - 7 * i) case final monday)
        TrainingWeek(
          monday: monday,
          sessions: [...sessions.where((s) => !s.isRunning && mondayOf(s.startedAt) == monday)],
          activities: [...activities.where((a) => mondayOf(a.day) == monday)],
        ),
  ];
}
