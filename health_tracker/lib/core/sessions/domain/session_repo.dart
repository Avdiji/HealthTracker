import 'session_entity.dart';
import 'set_log_entity.dart';

/// A set together with when its session happened.
final class DatedSet {
  const DatedSet(this.set, this.at, this.sessionId, this.sessionName);
  final SetLog set;
  final DateTime at;
  final int sessionId;
  final String sessionName;
}

abstract interface class SessionRepo {
  Stream<List<Session>> watchRange(DateTime from, DateTime to);
  Future<List<Session>> getRange(DateTime from, DateTime to);
  Stream<Session?> watchById(int id);
  Future<Session?> byId(int id);
  Stream<Session?> watchRunning();
  Future<Session?> getRunning();

  /// Inserts the session with all its sets; returns the id.
  Future<int> insert(Session session);

  /// Updates the session's own fields (not its sets).
  Future<void> update(Session session);
  Future<void> delete(int id);

  /// Replaces every set of a session.
  Future<void> replaceSets(int sessionId, List<SetLog> sets);

  /// Replaces the skipped sets of a running session.
  Future<void> saveSkips(Session session, List<SkippedSet> skips);

  Future<int> addSet(int sessionId, SetLog set);
  Future<void> updateSet(SetLog set);
  Future<void> deleteSet(int setId);

  /// Runs [action] as one change: all of it is stored, or nothing.
  Future<T> atomic<T>(Future<T> Function() action);

  /// Every set of an exercise, oldest first.
  Future<List<DatedSet>> setsForExercise(int exerciseId);

  /// Sets of the most recent finished session that contains the exercise.
  Future<List<SetLog>> lastSetsFor(int exerciseId, {int? excludeSessionId});

  /// When the exercise was last done in a finished session of this workout.
  Future<DateTime?> lastDoneIn(int workoutId, int exerciseId);

  /// Number of finished sessions per exercise id.
  Future<Map<int, int>> sessionCounts();

  /// Best value per exercise id (by [SetLog.score]).
  Future<Map<int, SetLog>> bestSets();
}
