import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../services/db/kv_store.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../domain/session_entity.dart';
import '../domain/session_repo.dart';
import '../domain/set_log_entity.dart';

final class SessionRepoImpl implements SessionRepo {
  const SessionRepoImpl(this._db);
  final AppDatabase _db;

  static SetLog _set(SetLogRow r, ExerciseRow e) => SetLog(
    id: r.id,
    exerciseId: r.exerciseId,
    exerciseName: e.name,
    trackingType: TrackingType.values.asNameMap()[e.trackingType] ?? TrackingType.repsWeight,
    exerciseOrder: r.exerciseOrder,
    setIndex: r.setIndex,
    weight: r.weight,
    reps: r.reps,
    durationSec: r.durationSec,
    distance: r.distance,
    isPr: r.isPr,
    loggedAt: r.loggedAt,
  );

  Future<List<Session>> _load(List<SessionRow> rows) async {
    if (rows.isEmpty) return [];
    final q =
        _db.select(_db.setLogs).join([innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.setLogs.exerciseId))])
          ..where(_db.setLogs.sessionId.isIn(rows.map((r) => r.id)))
          ..orderBy([OrderingTerm.asc(_db.setLogs.exerciseOrder), OrderingTerm.asc(_db.setLogs.setIndex)]);
    final bySession = <int, List<SetLog>>{};
    for (final r in await q.get()) {
      final s = r.readTable(_db.setLogs);
      (bySession[s.sessionId] ??= []).add(_set(s, r.readTable(_db.exercises)));
    }
    final skips = rows.any((r) => r.endedAt == null) ? await KvStore(_db).read(KvKeys.skippedSets) : null;
    return [
      for (final r in rows)
        Session(
          id: r.id,
          name: r.name,
          workoutId: r.workoutId,
          startedAt: r.startedAt,
          endedAt: r.endedAt,
          kcalBurned: r.kcalBurned,
          kcalManual: r.kcalManual,
          notes: r.notes,
          source: r.source,
          sets: bySession[r.id] ?? const [],
          skips: r.endedAt == null ? _skips(skips, r) : const [],
        ),
    ];
  }

  /// One workout runs at a time, so there is one document. The start time keeps it from matching another session after
  /// a backup was imported.
  static List<SkippedSet> _skips(Map<String, dynamic>? j, SessionRow r) =>
      j == null || j['session'] != r.id || j['started'] != r.startedAt.millisecondsSinceEpoch
      ? const []
      : [
          for (final s in (j['sets'] as List).cast<Map<String, dynamic>>())
            SkippedSet(exerciseId: s['exercise'] as int, after: s['after'] as int),
        ];

  @override
  Future<void> saveSkips(Session s, List<SkippedSet> skips) => KvStore(_db).write(KvKeys.skippedSets, {
    'session': s.id,
    'started': s.startedAt.millisecondsSinceEpoch,
    'sets': [
      for (final x in skips) {'exercise': x.exerciseId, 'after': x.after},
    ],
  });

  List<ResultSetImplementation<dynamic, dynamic>> get _tables => [_db.sessions, _db.setLogs, _db.exercises];

  SimpleSelectStatement<$SessionsTable, SessionRow> _range(DateTime from, DateTime to) => _db.select(_db.sessions)
    ..where((t) => t.startedAt.isBiggerOrEqualValue(from) & t.startedAt.isSmallerThanValue(to))
    ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]);

  @override
  Stream<List<Session>> watchRange(DateTime from, DateTime to) => _db.watchOn(_tables, () => getRange(from, to));

  @override
  Future<List<Session>> getRange(DateTime from, DateTime to) async => _load(await _range(from, to).get());

  @override
  Stream<Session?> watchById(int id) => _db.watchOn(_tables, () => byId(id));

  @override
  Future<Session?> byId(int id) async {
    final l = await _load(await (_db.select(_db.sessions)..where((t) => t.id.equals(id))).get());
    return l.isEmpty ? null : l.first;
  }

  @override
  Stream<Session?> watchRunning() => _db.watchOn(_tables, getRunning);

  @override
  Future<Session?> getRunning() async {
    final l = await _load(
      await (_db.select(_db.sessions)
            ..where((t) => t.endedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(1))
          .get(),
    );
    return l.isEmpty ? null : l.first;
  }

  SessionsCompanion _comp(Session s) => SessionsCompanion(
    name: Value(s.name),
    workoutId: Value(s.workoutId),
    startedAt: Value(s.startedAt),
    endedAt: Value(s.endedAt),
    kcalBurned: Value(s.kcalBurned),
    kcalManual: Value(s.kcalManual),
    notes: Value(s.notes),
    source: Value(s.source),
  );

  SetLogsCompanion _setComp(int sessionId, SetLog s) => SetLogsCompanion.insert(
    sessionId: sessionId,
    exerciseId: s.exerciseId,
    exerciseOrder: s.exerciseOrder,
    setIndex: s.setIndex,
    weight: Value(s.weight),
    reps: Value(s.reps),
    durationSec: Value(s.durationSec),
    distance: Value(s.distance),
    isPr: Value(s.isPr),
    loggedAt: s.loggedAt == null ? const Value.absent() : Value(s.loggedAt!),
  );

  @override
  Future<int> insert(Session s) => _db.transaction(() async {
    final id = await _db.into(_db.sessions).insert(_comp(s));
    for (final set in s.sets) {
      await _db.into(_db.setLogs).insert(_setComp(id, set));
    }
    return id;
  });

  @override
  Future<void> update(Session s) => (_db.update(_db.sessions)..where((t) => t.id.equals(s.id!))).write(_comp(s));

  @override
  Future<void> delete(int id) => (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> replaceSets(int sessionId, List<SetLog> sets) => _db.transaction(() async {
    await (_db.delete(_db.setLogs)..where((t) => t.sessionId.equals(sessionId))).go();
    for (final set in sets) {
      await _db.into(_db.setLogs).insert(_setComp(sessionId, set));
    }
  });

  @override
  Future<T> atomic<T>(Future<T> Function() action) => _db.transaction(action);

  @override
  Future<int> addSet(int sessionId, SetLog set) => _db.into(_db.setLogs).insert(_setComp(sessionId, set));

  @override
  Future<void> updateSet(SetLog s) => (_db.update(_db.setLogs)..where((t) => t.id.equals(s.id!))).write(
    SetLogsCompanion(
      weight: Value(s.weight),
      reps: Value(s.reps),
      durationSec: Value(s.durationSec),
      distance: Value(s.distance),
      isPr: Value(s.isPr),
    ),
  );

  @override
  Future<void> deleteSet(int setId) => (_db.delete(_db.setLogs)..where((t) => t.id.equals(setId))).go();

  @override
  Future<List<DatedSet>> setsForExercise(int exerciseId) async {
    final q =
        _db.select(_db.setLogs).join([
            innerJoin(_db.sessions, _db.sessions.id.equalsExp(_db.setLogs.sessionId)),
            innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.setLogs.exerciseId)),
          ])
          ..where(_db.setLogs.exerciseId.equals(exerciseId))
          ..orderBy([OrderingTerm.asc(_db.sessions.startedAt), OrderingTerm.asc(_db.setLogs.setIndex)]);
    return [
      for (final r in await q.get())
        DatedSet(
          _set(r.readTable(_db.setLogs), r.readTable(_db.exercises)),
          r.readTable(_db.sessions).startedAt,
          r.readTable(_db.sessions).id,
          r.readTable(_db.sessions).name,
        ),
    ];
  }

  @override
  Future<List<SetLog>> lastSetsFor(int exerciseId, {int? excludeSessionId}) async {
    final q = _db.select(_db.sessions).join([innerJoin(_db.setLogs, _db.setLogs.sessionId.equalsExp(_db.sessions.id))])
      ..where(
        _db.setLogs.exerciseId.equals(exerciseId) &
            _db.sessions.endedAt.isNotNull() &
            (excludeSessionId == null ? const Constant(true) : _db.sessions.id.equals(excludeSessionId).not()),
      )
      ..orderBy([OrderingTerm.desc(_db.sessions.startedAt)])
      ..limit(1);
    final row = await q.getSingleOrNull();
    if (row == null) return [];
    final sessionId = row.readTable(_db.sessions).id;
    final sets =
        await (_db.select(_db.setLogs).join([
                innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.setLogs.exerciseId)),
              ])
              ..where(_db.setLogs.sessionId.equals(sessionId) & _db.setLogs.exerciseId.equals(exerciseId))
              ..orderBy([OrderingTerm.asc(_db.setLogs.setIndex)]))
            .get();
    return [for (final r in sets) _set(r.readTable(_db.setLogs), r.readTable(_db.exercises))];
  }

  @override
  Future<DateTime?> lastDoneIn(int workoutId, int exerciseId) {
    final last = _db.sessions.startedAt.max();
    final q =
        _db.selectOnly(_db.sessions).join([innerJoin(_db.setLogs, _db.setLogs.sessionId.equalsExp(_db.sessions.id))])
          ..addColumns([last])
          ..where(
            _db.sessions.workoutId.equals(workoutId) &
                _db.setLogs.exerciseId.equals(exerciseId) &
                _db.sessions.endedAt.isNotNull(),
          );
    return q.map((r) => r.read(last)).getSingle();
  }

  @override
  Future<Map<int, int>> sessionCounts() async {
    final n = _db.setLogs.sessionId.count(distinct: true);
    final q =
        _db.selectOnly(_db.setLogs).join([innerJoin(_db.sessions, _db.sessions.id.equalsExp(_db.setLogs.sessionId))])
          ..addColumns([_db.setLogs.exerciseId, n])
          ..where(_db.sessions.endedAt.isNotNull())
          ..groupBy([_db.setLogs.exerciseId]);
    return {for (final r in await q.get()) r.read(_db.setLogs.exerciseId)!: r.read(n)!};
  }

  @override
  Future<Map<int, SetLog>> bestSets() async {
    final q = _db.select(_db.setLogs).join([
      innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.setLogs.exerciseId)),
    ]);
    final best = <int, SetLog>{};
    for (final r in await q.get()) {
      final s = _set(r.readTable(_db.setLogs), r.readTable(_db.exercises));
      final b = best[s.exerciseId];
      if (b == null || s.score > b.score) best[s.exerciseId] = s;
    }
    return best;
  }
}

final sessionRepoProvider = Provider<SessionRepo>((ref) => SessionRepoImpl(ref.watch(appDatabaseProvider)));
