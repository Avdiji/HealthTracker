import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/iterable_ext.dart';
import '../../body/data/body_repo_impl.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../nutrition/domain/energy_calculator.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../nutrition/state/daily_log_provider.dart';
import '../../saved_foods/data/saved_food_repo_impl.dart';
import '../../schedule/data/schedule_repo_impl.dart';
import '../../schedule/state/schedule_provider.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_usecases.dart';
import '../../sessions/domain/set_log_entity.dart';
import '../../settings/data/settings_repo_impl.dart';
import '../../training_check/state/training_check_provider.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../domain/home_widget_entity.dart';

/// Carries out the buttons of the widgets that save something: `htwidget://save/<action>?…`. The widget may be older
/// than the data, so every action first checks that what it is about is still there, and else does nothing.
final class WidgetActions {
  const WidgetActions(this._ref);
  final Ref _ref;

  static const scheme = 'htwidget';

  /// Returns what can be undone in the food widget after this action; null when nothing can.
  Future<WidgetUndo?> call(Uri uri, {WidgetUndo? undo, DateTime? now}) async {
    final q = uri.queryParameters, action = uri.pathSegments.firstOrNull;
    int? id(String k) => int.tryParse(q[k] ?? '');
    final at = now ?? DateTime.now();
    switch (action) {
      case 'log':
        return _log(id('saved'), id('meal'), at) ?? undo;
      case 'undo':
        if (undo != null && id('entry') == undo.entryId) await _ref.read(deleteLogEntryProvider)(undo.entryId);
        return null;
      case 'start':
        await _start(id('workout'));
      case 'set':
        await _set(q);
      case 'unset':
        await _unset(id('session'));
      case 'finish':
        await _finish(id('session'));
      case 'skip' || 'move':
        await _plan(q, at);
    }
    return undo;
  }

  Future<WidgetUndo>? _log(int? savedId, int? meal, DateTime now) {
    if (savedId == null || meal == null || meal < 0 || meal >= Meal.values.length) return null;
    return _ref.read(savedFoodRepoProvider).getAll().then((all) async {
      final s = all.firstWhereOrNull((f) => f.id == savedId);
      if (s == null) throw StateError('Saved item $savedId is gone');
      final entry = await _ref.read(addEntryProvider)(
        name: s.name,
        grams: s.grams,
        macros: s.macros,
        note: s.note,
        meal: Meal.values[meal],
        day: now.dateOnly,
        source: LogSource.saved,
        savedId: savedId,
      );
      return (entryId: entry, savedId: savedId, meal: meal);
    });
  }

  Future<void> _start(int? workoutId) async {
    final w = workoutId == null ? null : await _ref.read(workoutRepoProvider).byId(workoutId);
    if (w != null) await StartSessionUseCase(_ref.read(sessionRepoProvider))(workout: w);
  }

  Future<Session?> _running(int? id) async {
    final s = await _ref.read(sessionRepoProvider).getRunning();
    return s != null && s.id == id ? s : null;
  }

  Future<void> _set(Map<String, String> q) async {
    final repo = _ref.read(sessionRepoProvider);
    final s = await _running(int.tryParse(q['session'] ?? ''));
    if (s == null) return;
    final workout = s.workoutId == null ? null : await _ref.read(workoutRepoProvider).byId(s.workoutId!);
    final items = sessionItems(s, workout);
    final i = items.indexWhere((x) => '${x.exercise.id}' == q['exercise']);
    if (i < 0) return;
    final e = items[i].exercise, done = s.sets.where((x) => x.exerciseId == e.id).length;
    // Tapped twice, or logged in the app meanwhile.
    if ('$done' != q['done']) return;
    final units = (await _ref.read(settingsRepoProvider).getSettings()).units;
    final t = e.trackingType;
    final weight = double.tryParse(q['weight'] ?? ''), seconds = int.tryParse(q['seconds'] ?? '');
    await LogSetUseCase(repo)(
      s.id!,
      SetLog(
        exerciseId: e.id!,
        exerciseName: e.name,
        trackingType: t,
        exerciseOrder: i,
        setIndex: done,
        weight: t == TrackingType.repsWeight && weight != null ? units.weightIn(weight) : null,
        reps: t == TrackingType.repsWeight || t == TrackingType.reps ? int.tryParse(q['reps'] ?? '') : null,
        durationSec: t == TrackingType.time || (t == TrackingType.distance && (seconds ?? 0) > 0) ? seconds : null,
        distance: t == TrackingType.distance ? double.tryParse(q['distance'] ?? '') : null,
      ),
    );
    if (isComplete((await repo.byId(s.id!))!, workout)) await _finish(s.id);
  }

  Future<void> _unset(int? sessionId) async {
    final s = await _running(sessionId);
    if (s == null || s.sets.isEmpty) return;
    await _ref.read(sessionRepoProvider).deleteSet(s.sets.reduce((a, b) => a.id! > b.id! ? a : b).id!);
  }

  Future<void> _finish(int? sessionId) async {
    final s = await _running(sessionId);
    if (s == null) return;
    final repo = _ref.read(sessionRepoProvider);
    // Nothing was done, so there is nothing to keep.
    if (s.sets.isEmpty) return repo.delete(s.id!);
    final profile = await _ref.read(settingsRepoProvider).getProfile();
    final weight = (await _ref.read(bodyRepoProvider).latestWeight())?.weight;
    final done = await FinishSessionUseCase(repo, const EstimateSessionKcalUseCase())(
      s.id!,
      bmr: profile == null ? 1700 : EnergyCalculator.bmrFor(profile, weightKg: weight),
    );
    // Runs on its own; whoever owns the database waits for `done`.
    _ref.read(trainingCheckRunnerProvider).afterWorkout(done).ignore();
  }

  Future<void> _plan(Map<String, String> q, DateTime now) async {
    final today = now.dateOnly;
    final p = (await _ref.read(scheduleRepoProvider).get()).focus(today);
    if (p == null || '${p.workoutId}' != q['workout'] || p.planDay.dayKey != q['planDay']) return;
    switch (q['to']) {
      case null:
        await _ref.read(skipPlannedProvider)(p, now: now);
      case 'today':
        await _ref.read(movePlannedProvider)(p, today, now: now);
      case 'tomorrow':
        await _ref.read(movePlannedProvider)(p, today.addDays(1), now: now);
    }
  }
}

final widgetActionsProvider = Provider(WidgetActions.new);
