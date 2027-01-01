import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/date_fmt.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/iterable_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../../utils/formatters/units.dart';
import '../../assistant/data/assistant_repo_impl.dart';
import '../../body/data/body_repo_impl.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../nutrition/data/nutrition_repo_impl.dart';
import '../../nutrition/domain/daily_summary_entity.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../nutrition/domain/nutrition_goal_entity.dart';
import '../../nutrition/domain/nutrition_usecases.dart';
import '../../progress/domain/exercise_stats_entity.dart';
import '../../progress/domain/progress_point_entity.dart';
import '../../progress/domain/progress_usecases.dart';
import '../../progress/domain/training_week_entity.dart';
import '../../saved_foods/data/saved_food_repo_impl.dart';
import '../../saved_foods/domain/saved_food_entity.dart';
import '../../schedule/data/schedule_repo_impl.dart';
import '../../schedule/domain/schedule_entity.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/session_usecases.dart';
import '../../sessions/domain/set_log_entity.dart';
import '../../settings/data/settings_repo_impl.dart';
import '../../settings/domain/user_profile_entity.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_entity.dart';
import '../../workouts/domain/workout_exercise_entity.dart';
import '../domain/home_widget_entity.dart';
import '../domain/muscle.dart';

typedef _Json = Map<String, Object?>;

/// Everything the home-screen widgets show, as JSON with finished texts in the user's language and units. The Android
/// side only draws it (docs/Filestructure.md §6e), so widgets also work while the app is closed.
final class WidgetSnapshotBuilder {
  const WidgetSnapshotBuilder(this._ref);
  final Ref _ref;

  static const _savedShown = 12;
  static const _exercisesShown = 60;

  Future<Map<String, Object?>> call({DateTime? now, WidgetUndo? undo}) async {
    final at = now ?? DateTime.now(), today = at.dateOnly;
    final settings = await _ref.read(settingsRepoProvider).getSettings();
    final from = [today.monthStart, today.weekStart, today.addDays(-7)].reduce((a, b) => a.isBefore(b) ? a : b);
    final to = today.nextMonthStart.addDays(7);
    final food = _ref.read(nutritionRepoProvider);
    final history = await _ref.read(sessionRepoProvider).getRange(DateTime(2000), today.addDays(1));
    final d = _Data(
      now: at,
      today: today,
      u: settings.units,
      profile: await _ref.read(settingsRepoProvider).getProfile(),
      goal: await food.getGoal(),
      body: await _ref.read(bodyRepoProvider).getRange(DateTime(2000), today.addDays(1)),
      sessions: history.where((s) => !s.isRunning).toList(),
      running: await _ref.read(sessionRepoProvider).getRunning(),
      entries: await food.getRange(from, to),
      activities: await food.getActivities(from.isBefore(today.addDays(-56)) ? from : today.addDays(-56), to),
      saved: await _ref.read(savedFoodRepoProvider).getAll(),
      schedule: await _ref.read(scheduleRepoProvider).get(),
      workouts: await _ref.read(workoutRepoProvider).getAll(),
      exercises: {for (final e in await _ref.read(exerciseRepoProvider).getAll()) e.id!: e},
      from: from,
      to: to,
    );
    final ai = (await _ref.read(assistantRepoProvider).getConfig()).isReady;
    return {
      'v': 1,
      'day': today.dayKey,
      'ai': ai,
      'dec': 1.5.trim[1],
      'onboarded': settings.onboarded,
      't': _texts(d.u),
      // The meal that fits each hour of the day.
      'mealAt': [for (var h = 0; h < 24; h++) Meal.forTime(DateTime(2000, 1, 1, h, 31)).index],
      'food': _food(d, undo),
      'workout': await _workout(d),
      'stats': _stats(d),
      'month': _month(d),
      'muscles': _muscles(d),
    };
  }

  static _Json _texts(Units u) => {
    'saved': l10n.saved,
    'new': l10n.newItem,
    'protein': l10n.protein,
    'left': l10n.widgetLeft,
    'over': l10n.widgetOver,
    'logged': l10n.widgetLogged,
    'undo': l10n.widgetUndo,
    'askAi': l10n.askAi,
    'dictate': l10n.dictate,
    'photo': l10n.takePhoto,
    'barcode': l10n.barcode,
    'addFood': l10n.addFood,
    'start': l10n.start,
    'skip': l10n.skip,
    'move': l10n.move,
    'keep': l10n.widgetKeep,
    'today': l10n.today,
    'tomorrow': l10n.widgetTomorrow,
    'otherDay': l10n.widgetOtherDay,
    'back': l10n.back,
    'orderStays': l10n.widgetOrderStays,
    'after': l10n.widgetAfterThat,
    'logSet': l10n.widgetLogSet,
    'finish': l10n.finish,
    'doneToday': l10n.widgetDoneToday,
    'done': l10n.done,
    'startEarly': l10n.widgetStartEarly,
    'openApp': l10n.widgetOpenApp,
    'reps': l10n.repsUnit,
    'weightUnit': u.w,
    'time': l10n.trackTime,
    'moreWeight': l10n.widgetMore(u.w),
    'lessWeight': l10n.widgetLess(u.w),
    'moreReps': l10n.widgetMore(l10n.repsUnit),
    'lessReps': l10n.widgetLess(l10n.repsUnit),
    'noData': l10n.widgetNoData,
    'week': l10n.week,
    'thisWeek': l10n.thisWeek,
    'kcal': u.e,
    'onTarget': l10n.widgetOnTarget,
    'overTarget': l10n.widgetOverTarget,
    'underTarget': l10n.widgetUnderTarget,
    'workout': l10n.workout,
    'sets': l10n.metricSets,
    'last7': l10n.widgetLast7Days,
    'muscles7': l10n.widgetMusclesWeek,
    'leastTrained': l10n.widgetLeastTrained,
    'least': l10n.widgetLeast,
    'front': l10n.widgetFront,
    'backSide': l10n.widgetBack,
    'pickStat': l10n.widgetPickStat,
    'pickFood': l10n.widgetPickFood,
  };

  // ---------------------------------------------------------------- food

  static _Json _food(_Data d, WidgetUndo? undo) {
    final s = d.summary(d.today);
    final left = s.kcalLeft, u = d.u, goal = d.goal;
    return {
      'value': u.fmtEnergy((left ?? s.eaten.kcal).abs()),
      'label': left == null
          ? l10n.eatenUnit(u.e)
          : left < 0
          ? l10n.widgetUnitOver(u.e)
          : l10n.widgetUnitLeft(u.e),
      'short': left == null
          ? l10n.eaten
          : left < 0
          ? l10n.widgetOver
          : l10n.widgetLeft,
      'meals': [
        for (final m in Meal.values)
          {
            'id': m.name,
            'name': m.tab,
            'kcal': s.entries.any((e) => e.meal == m) ? u.fmtEnergy(s.mealTotal(m).kcal) : '',
          },
      ],
      'protein': goal == null
          ? l10n.gramsValue('${s.eaten.protein.round()}')
          : l10n.gramsOfGoal('${s.eaten.protein.round()}', '${goal.protein.round()}'),
      'proteinPart': goal == null || goal.protein <= 0 ? 0 : math.min(1, s.eaten.protein / goal.protein),
      'saved': [
        for (final f in d.saved.take(_savedShown)) {'id': f.id, 'name': f.name, 'kcal': u.fmtEnergy(f.macros.kcal)},
      ],
      if (undo != null && s.entries.any((e) => e.id == undo.entryId))
        'undo': {'entry': undo.entryId, 'saved': undo.savedId, 'meal': undo.meal},
    };
  }

  // ------------------------------------------------------------- workout

  Future<_Json> _workout(_Data d) async {
    final running = d.running;
    if (running != null) return _runningWorkout(d, running);
    final today = d.today;
    final focus = d.schedule.focus(today);
    final open = focus != null && !focus.day.isAfter(today);
    final doneToday = d.sessions.where((s) => s.startedAt.isSameDay(today) && s.sets.isNotEmpty).firstOrNull;
    if (!open && doneToday != null) return _doneWorkout(d, doneToday, focus);
    if (focus != null) {
      final w = d.workouts.firstWhereOrNull((w) => w.id == focus.workoutId);
      final missed = focus.isMissed(today);
      return {
        'state': missed
            ? 'missed'
            : open
            ? 'plan'
            : 'next',
        'planDay': focus.planDay.dayKey,
        'day': focus.day.dayKey,
        ..._template(d, w, focus.name),
        'when': missed
            ? l10n.missedOn(_day(d, focus.day))
            : open
            ? l10n.today
            : l10n.nextPlannedOn(_day(d, focus.day)),
        'whenShort': missed ? l10n.missed : _day(d, focus.day),
        'skipQ': l10n.widgetSkipQ(focus.name),
        'moveQ': l10n.moveNamedTo(focus.name),
        'after': _after(d, focus),
      };
    }
    // Nothing planned: suggest what was not done for the longest time.
    if (d.workouts.isEmpty) return {'state': 'none', 'name': l10n.noExercisesYet, 'text': l10n.noWorkoutsYetNoAi};
    final last = <int, DateTime>{};
    for (final s in d.sessions) {
      if (s.workoutId != null) last.putIfAbsent(s.workoutId!, () => s.startedAt);
    }
    final w = d.workouts.reduce((a, b) {
      final x = last[a.id], y = last[b.id];
      if (x == null) return a;
      return y == null || y.isBefore(x) ? b : a;
    });
    final at = last[w.id];
    return {
      'state': 'free',
      ..._template(d, w, w.name),
      'when': at == null ? l10n.readyToStart : l10n.lastWorkoutWhen(DateFmt.relativeDays(at)),
      'whenShort': at == null ? '' : DateFmt.relativeDays(at),
      'after': const <Object>[],
    };
  }

  static _Json _template(_Data d, Workout? w, String name) => {
    'id': w?.id,
    'name': name,
    'count': l10n.exercisesCount(w?.exercises.length ?? 0),
    'sets': l10n.setsCount(w?.totalSets ?? 0),
    'split': [for (final (c, n) in w?.setsByCategory ?? const <(ExerciseCategory, int)>[]) _pair(c.name, n)],
    'exercises': [for (final e in w?.exercises ?? const <WorkoutExercise>[]) _exercise(d, e)],
  };

  static _Json _exercise(_Data d, WorkoutExercise e, {int? done}) {
    final s = e.summary(d.u), i = s.indexOf(' · ');
    return {
      'name': e.exercise.name,
      'detail': s,
      'short': (i < 0 ? s : s.substring(0, i)).replaceAll(' × ', '×'),
      'cat': e.exercise.category.name,
      if (done != null) 'progress': '$done/${e.targetSets}',
      if (done != null) 'complete': done >= e.targetSets,
    };
  }

  Future<_Json> _runningWorkout(_Data d, Session s) async {
    final w = d.workouts.firstWhereOrNull((w) => w.id == s.workoutId);
    final items = sessionItems(s, w);
    final base = {
      'state': 'run',
      'session': s.id,
      'id': w?.id,
      'name': s.displayName,
      'hasSets': s.sets.isNotEmpty,
      'exercises': [
        for (final i in items) _exercise(d, i, done: s.sets.where((x) => x.exerciseId == i.exercise.id).length),
      ],
    };
    if (items.isEmpty) return {...base, 'text': l10n.emptyWorkout};
    final at = continueAt(s, items), item = items[at];
    final e = item.exercise;
    final done = s.sets.where((x) => x.exerciseId == e.id).length;
    final p = await PrefillSetUseCase(_ref.read(sessionRepoProvider))(s, item);
    // Saved exercises carry their unit; the ones taken from the log do not.
    final unit = (d.exercises[e.id] ?? e).unitLabel;
    return {
      ...base,
      'current': at,
      'exercise': e.id,
      'exerciseName': e.name,
      'type': e.trackingType.name,
      'done': done,
      'target': math.max(item.targetSets, done),
      'setOf': l10n.widgetSetOf('${done + 1}', '${math.max(item.targetSets, done + 1)}'),
      'setShort': '${done + 1}/${math.max(item.targetSets, done + 1)}',
      // In the user's unit; the widget counts in it and sends it back.
      'weight': double.parse(d.u.weightOut(p.weight ?? 20).toStringAsFixed(2)),
      'weightStep': d.u.weightStep,
      'reps': p.reps ?? 8,
      'seconds': p.durationSec ?? (e.trackingType == TrackingType.distance ? 0 : 60),
      'distance': p.distance ?? 1,
      'distanceUnit': unit,
    };
  }

  static _Json _doneWorkout(_Data d, Session s, PlannedWorkout? next) {
    final w = d.workouts.firstWhereOrNull((w) => w.id == s.workoutId);
    return {
      'state': 'done',
      'session': s.id,
      'name': s.displayName,
      'logged': l10n.setsLogged(s.sets.length),
      'facts': [
        _pair(l10n.setsInline(s.sets.length), '${s.sets.length}'),
        if (s.volume > 0) _pair(l10n.unitVolume(d.u.w), d.u.weightOut(s.volume).grouped),
        _pair(d.u.e, s.kcalBurned == null ? '–' : '~${d.u.fmtEnergy(s.kcalBurned!)}'),
      ],
      'exercises': [
        for (final i in sessionItems(s, w))
          _exercise(d, i, done: s.sets.where((x) => x.exerciseId == i.exercise.id).length),
      ],
      if (next != null) 'next': l10n.widgetNextNamed(next.name, _day(d, next.day)),
    };
  }

  /// The planned workouts behind [focus], the next two weeks.
  static List<Object> _after(_Data d, PlannedWorkout focus) {
    final until = d.today.addDays(14);
    final list = <(DateTime, String)>[
      for (final p in d.schedule.upcoming(d.today, until, today: d.today))
        if (!p.inOrder && !(p.workoutId == focus.workoutId && p.day.isSameDay(focus.day))) (p.day, p.name),
      for (final (day, slot) in d.schedule.orderPreview(until, today: d.today))
        if (!slot.isRest && !(slot.workoutId == focus.workoutId && focus.inOrder && day.isSameDay(focus.day)))
          (day, slot.name),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (day, name) in list.take(3)) _pair(name, _day(d, day))];
  }

  // ---------------------------------------------------------- statistics

  static _Json _stats(_Data d) {
    final sets = <int, List<DatedSet>>{};
    for (final s in d.sessions.reversed) {
      for (final x in s.sets) {
        (sets[x.exerciseId] ??= []).add(DatedSet(x, s.startedAt, s.id!, s.name));
      }
    }
    // Most recently trained first.
    final trained = sets.keys.where(d.exercises.containsKey).toList()
      ..sort((a, b) => sets[b]!.last.at.compareTo(sets[a]!.last.at));
    return {
      'default': trained.isEmpty ? StatKey.weight : StatKey.exercise(trained.first),
      'items': {
        StatKey.weight: _weight(d),
        StatKey.kcal: _kcal(d),
        StatKey.balance: _balance(d),
        StatKey.workouts: _weeks(d),
        StatKey.records: _records(d, sets),
        for (final id in trained.take(_exercisesShown))
          StatKey.exercise(id): _exerciseStat(d, d.exercises[id]!, sets[id]!),
      },
    };
  }

  static (String, String) _main(_Data d, Exercise e, double v) => switch (e.trackingType) {
    TrackingType.repsWeight => (d.u.fmtWeight(v), d.u.w),
    TrackingType.reps => ('${v.round()}', l10n.repsUnit),
    TrackingType.time => (formatDuration(v.round()), ''),
    TrackingType.distance => (v.trim, e.unitLabel),
  };

  static String _change(_Data d, TrackingType t, double v) => v == 0
      ? ''
      : switch (t) {
          TrackingType.repsWeight => _signed(d.u.weightOut(v)),
          TrackingType.reps => v.signed(0),
          TrackingType.time => l10n.secondsValue(v.signed(0)),
          TrackingType.distance => _signed(v),
        };

  /// "+7.5", "+5"
  static String _signed(double v) {
    final r = v.roundTo(0.1);
    return '${r > 0
        ? '+'
        : r < 0
        ? '−'
        : '±'}${r.abs().trim}';
  }

  static _Json _exerciseStat(_Data d, Exercise e, List<DatedSet> sets) {
    final recent = ExerciseProgress.of(sets, ProgressMetric.max, from: ProgressRange.m3.from(d.now)).points;
    final all = ExerciseProgress.of(sets, ProgressMetric.max).points;
    final points = _last(recent.isEmpty ? all : recent, 14);
    final prs = {
      for (final x in sets)
        if (x.set.isPr) x.at,
    };
    final best = points.map((p) => p.value).reduce(math.max);
    final (v, unit) = _main(d, e, best);
    final stats = ExerciseStats.of(sets, now: d.now), t = e.trackingType;
    String label(SetLog s) => s.label(w: d.u.fmtWeight, unit: d.u.w, distanceUnit: e.unitLabel);
    final volume = stats.bestWorkout?.totals.volume ?? 0;
    final facts = [
      if (t == TrackingType.repsWeight)
        for (final n in const [1, 5, 10])
          if (stats.repMaxes.where((r) => r.$1 == n).firstOrNull case (_, final x)?)
            _pair(l10n.atLeastReps(n), d.u.weightWithUnit(x.set.weight ?? 0)),
      if (t != TrackingType.repsWeight && stats.bestSet != null) _pair(l10n.bestSet, label(stats.bestSet!.set)),
      if (volume > 0) _pair(l10n.widgetBestVolume, l10n.valueWithUnit(d.u.weightOut(volume).grouped, d.u.w)),
      _pair(l10n.workouts, '${stats.totals.workouts}'),
      if (stats.totals.lastAt != null) _pair(l10n.widgetLastDone, _past(d, stats.totals.lastAt!)),
    ];
    return {
      'title': e.name,
      'short': e.name,
      'value': v,
      'unit': unit,
      'change': _change(d, t, best - points.first.value),
      'period': l10n.widget3Months,
      'line': [for (final p in points) t == TrackingType.repsWeight ? d.u.weightOut(p.value) : p.value],
      'marks': [
        for (final (i, p) in points.indexed)
          if (prs.contains(p.at)) i,
      ],
      if (t == TrackingType.time) 'axis': 'time',
      ..._facts(facts),
    };
  }

  static _Json _weight(_Data d) {
    final all = d.body.where((b) => b.weight != null).toList();
    final base = {'title': l10n.widgetBodyWeight, 'short': l10n.weight, 'unit': d.u.w, 'period': l10n.widget3Months};
    if (all.isEmpty) return {...base, 'value': '–', 'change': '', 'facts': const <Object>[], 'more': const <Object>[]};
    final from = ProgressRange.m3.from(d.now)!;
    var range = all.where((b) => !b.day.isBefore(from)).toList();
    if (range.isEmpty) range = [all.last];
    final first = range.first.weight!, last = range.last.weight!, target = d.profile?.targetWeightKg;
    final days = range.first.day.daysUntil(range.last.day);
    final step = math.max(1, (range.length / 24).ceil());
    return {
      ...base,
      'value': d.u.fmtWeight(last),
      'change': range.length < 2 ? '' : _signed(d.u.weightOut(last - first)),
      'line': [for (var i = range.length - 1; i >= 0; i -= step) d.u.weightOut(range[i].weight!)].reversed.toList(),
      if (target != null) 'target': d.u.weightOut(target),
      ..._facts([
        if (target != null) _pair(l10n.widgetTarget, d.u.weightWithUnit(target)),
        if (target != null) _pair(l10n.widgetToGo, d.u.weightWithUnit((target - last).abs())),
        if (days >= 7) _pair(l10n.widgetPerWeek, d.u.weightOut((last - first) / days * 7).signed(2)),
        _pair(l10n.widgetHighest, d.u.weightWithUnit(range.map((b) => b.weight!).reduce(math.max))),
        _pair(l10n.widgetLowest, d.u.weightWithUnit(range.map((b) => b.weight!).reduce(math.min))),
        _pair(l10n.widgetWeighIns, '${range.length}'),
      ]),
    };
  }

  static List<DateTime> _week(_Data d) => Days.range(d.today.addDays(-6), d.today);

  /// Logged days for an average. Today is not over yet, so it only counts when there is nothing else.
  static List<DailySummary> _logged(_Data d, Iterable<DailySummary> days) {
    final l = days.where((s) => s.entries.isNotEmpty).toList();
    final past = l.where((s) => s.day.isBefore(d.today)).toList();
    return past.isEmpty ? l : past;
  }

  static _Json _kcal(_Data d) {
    final u = d.u, goal = d.goal;
    final days = [for (final x in _week(d)) d.summary(x)], logged = _logged(d, days);
    final avg = logged.map((s) => s.eaten.kcal).average;
    String grams(double Function(Macros) f) =>
        l10n.gramsValue('${(logged.map((s) => f(s.eaten)).average ?? 0).round()}');
    return {
      'title': l10n.widgetAverage(u.e),
      'short': u.e,
      'value': avg == null ? '–' : u.fmtEnergy(avg),
      'unit': u.e,
      'change': avg == null || goal == null ? '' : u.energyOut(avg - goal.kcal).signedGrouped,
      'period': l10n.widget7Days,
      if (avg != null) 'bars': [for (final s in days) u.energyOut(s.eaten.kcal)],
      'high': [for (final s in days) s.status == DayStatus.over],
      'labels': [for (final s in days) DateFmt.weekdayLetters[s.day.weekday - 1]],
      if (goal != null) 'target': u.energyOut(goal.kcal),
      ..._facts([
        if (avg != null) _pair(l10n.protein, grams((m) => m.protein)),
        if (avg != null && goal != null)
          _pair(
            l10n.widgetOnTarget,
            l10n.widgetOfDays('${logged.where((s) => s.status == DayStatus.onTarget).length}', '${logged.length}'),
          ),
        if (goal != null) _pair(l10n.widgetTarget, u.fmtEnergy(goal.kcal)),
        if (avg != null) _pair(l10n.carbs, grams((m) => m.carbs)),
        if (avg != null) _pair(l10n.fat, grams((m) => m.fat)),
        if (avg != null) _pair(l10n.widgetHighest, u.fmtEnergy(logged.map((s) => s.eaten.kcal).reduce(math.max))),
      ]),
    };
  }

  static _Json _balance(_Data d) {
    final u = d.u;
    // Until yesterday: a day that is still going on would look like a huge deficit.
    final days = [for (final x in _week(d)) d.summary(x.addDays(-1))];
    final logged = _logged(d, days).where((s) => s.balance != null).toList();
    final avg = logged.map((s) => s.balance!).average;
    final bars = [for (final s in days) s.entries.isEmpty ? 0.0 : u.energyOut(s.balance ?? 0)];
    return {
      'title': l10n.widgetBalance,
      'short': l10n.widgetBalanceShort,
      'value': avg == null ? '–' : u.energyOut(avg).signedGrouped,
      'unit': u.e,
      'change': '',
      'period': l10n.widget7Days,
      if (avg != null) 'bars': bars,
      'high': [for (final b in bars) b > 0],
      'labels': [for (final s in days) DateFmt.weekdayLetters[s.day.weekday - 1]],
      ..._facts([
        if (avg != null) ...[
          _pair(l10n.widgetEaten, u.fmtEnergy(logged.map((s) => s.eaten.kcal).average!)),
          _pair(l10n.burned, u.fmtEnergy(logged.map((s) => s.out!.total).average!)),
          _pair(l10n.widgetWeekTotal, u.energyOut(logged.map((s) => s.balance!).sum).signedGrouped),
          _pair(l10n.widgetFromWorkouts, u.energyWithUnit(days.map((s) => s.out?.workouts ?? 0).sum)),
          _pair(
            l10n.widgetDaysBelow,
            l10n.widgetOfDays('${logged.where((s) => s.balance! < 0).length}', '${logged.length}'),
          ),
        ],
      ]),
    };
  }

  static _Json _weeks(_Data d) {
    final weeks = trainingWeeks(d.sessions, const [], until: d.today, count: 8);
    final counts = [for (final w in weeks) w.sessions.length];
    final before = counts.sublist(0, counts.length - 1);
    final all = d.sessions;
    final byWeek = all.groupBy((s) => mondayOf(s.startedAt)).values.map((l) => l.length);
    final volume = d.u.weightOut(weeks.last.total(TrainingMetric.volume));
    return {
      'title': l10n.workouts,
      'short': l10n.workouts,
      'value': '${counts.last}',
      'unit': l10n.thisWeek,
      'unitLong': true,
      'change': '',
      'period': l10n.widget8Weeks,
      if (all.isNotEmpty) 'bars': counts,
      'labels': [for (final w in weeks) '${w.monday.day}'],
      ..._facts([
        if (all.isNotEmpty) ...[
          _pair(l10n.widgetPerWeek, (before.average ?? 0).roundTo(0.1).trim),
          _pair(l10n.metricSets, weeks.last.total(TrainingMetric.sets).grouped),
          _pair(l10n.metricVolume, l10n.valueWithUnit(volume.grouped, d.u.w)),
          _pair(l10n.widgetBestWeek, '${byWeek.reduce(math.max)}'),
          _pair(
            l10n.widgetThisMonth,
            '${all.where((s) => s.startedAt.year == d.today.year && s.startedAt.month == d.today.month).length}',
          ),
          _pair(l10n.widgetThisYear, '${all.where((s) => s.startedAt.year == d.today.year).length}'),
        ],
      ]),
    };
  }

  /// The newest record of every exercise.
  static _Json _records(_Data d, Map<int, List<DatedSet>> sets) {
    final latest = <(Exercise, DatedSet, double)>[];
    for (final MapEntry(key: id, value: list) in sets.entries) {
      final i = list.lastIndexWhere((x) => x.set.isPr), e = d.exercises[id];
      if (i < 0 || e == null) continue;
      final before = list.take(i).map((x) => mainValue(x.set)).fold(0.0, math.max);
      latest.add((e, list[i], before));
    }
    latest.sort((a, b) => b.$2.at.compareTo(a.$2.at));
    final top = latest.firstOrNull;
    final (v, unit) = top == null ? ('–', '') : _main(d, top.$1, mainValue(top.$2.set));
    return {
      'title': l10n.widgetLatestRecord,
      'short': top?.$1.name ?? l10n.records,
      'value': v,
      'unit': unit,
      'change': top == null ? '' : _change(d, top.$1.trackingType, mainValue(top.$2.set) - top.$3),
      'period': top?.$1.name ?? '',
      'records': [
        for (final (e, x, _) in latest.take(9))
          {
            'name': e.name,
            'value': switch (_main(d, e, mainValue(x.set))) {
              (final v, '') => v,
              (final v, final unit) => l10n.valueWithUnit(v, unit),
            },
            'day': _past(d, x.at),
          },
      ],
      'facts': const <Object>[],
      'more': const <Object>[],
    };
  }

  // --------------------------------------------------------------- month

  static _Json _month(_Data d) {
    final first = d.today.monthStart, last = d.today.nextMonthStart.addDays(-1);
    final workoutDays = {for (final s in d.sessions) s.startedAt.dayKey};
    String code(DateTime day) {
      if (day.isAfter(d.today)) return 'f';
      final c = switch (d.summary(day).status) {
        DayStatus.empty => 'n',
        DayStatus.under => 'u',
        DayStatus.onTarget => 'o',
        DayStatus.over => 'a',
      };
      return workoutDays.contains(day.dayKey) ? c.toUpperCase() : c;
    }

    final cells = <String>[], averages = <String>[];
    for (var start = first.weekStart; !start.isAfter(last); start = start.addDays(7)) {
      final days = [for (var i = 0; i < 7; i++) start.addDays(i)];
      cells.addAll(days.map((x) => x.month == first.month ? code(x) : 'x'));
      final avg = _logged(
        d,
        days.where((x) => x.month == first.month && !x.isAfter(d.today)).map(d.summary),
      ).map((s) => s.eaten.kcal).average;
      averages.add(avg == null ? '–' : d.u.fmtEnergy(avg));
    }
    final week = [for (var i = 0; i < 7; i++) d.today.weekStart.addDays(i)];
    final past = Days.range(first, d.today).map(d.summary).where((s) => s.entries.isNotEmpty).toList();
    final onTarget = past.where((s) => s.status == DayStatus.onTarget).length;
    final protein = _logged(d, past).map((s) => s.eaten.protein).average;
    final weights = d.body.where((b) => b.weight != null).toList();
    final before = weights.where((b) => b.day.isBefore(first)).lastOrNull;
    final inMonth = weights.where((b) => !b.day.isBefore(first)).toList();
    final base = before ?? inMonth.firstOrNull;
    final change = inMonth.isEmpty || base == inMonth.last ? null : inMonth.last.weight! - base!.weight!;
    final n = d.sessions.where((s) => !s.startedAt.isBefore(first)).length;
    final inWeek = d.sessions.where((s) => !s.startedAt.isBefore(week.first)).length;
    return {
      'name': DateFmt.month(d.today),
      'count': '$n',
      'countLabel': l10n.workoutsInline(n),
      'letters': DateFmt.weekdayLetters,
      'cells': cells,
      'today': first.weekStart.daysUntil(d.today),
      'averages': averages,
      'week': week.map(code).toList(),
      'weekToday': d.today.weekday - 1,
      'weekCount': '$inWeek',
      'weekLabel': l10n.workoutsInline(inWeek),
      'weekText': l10n.workoutsCount(inWeek),
      'facts': [
        _pair(l10n.widgetOnTarget, past.isEmpty ? '–' : l10n.widgetOfDays('$onTarget', '${past.length}')),
        _pair(l10n.protein, protein == null ? '–' : l10n.gramsValue('${protein.round()}')),
        _pair(l10n.weight, change == null ? '–' : l10n.valueWithUnit(_signed(d.u.weightOut(change)), d.u.w)),
      ],
    };
  }

  // ------------------------------------------------------------- muscles

  static _Json _muscles(_Data d) {
    final from = d.today.addDays(-6);
    final n = {for (final m in Muscle.values) m: 0};
    final sessions = [...d.sessions, ?d.running].where((s) => !s.startedAt.isBefore(from));
    for (final x in sessions.expand((s) => s.sets)) {
      final e = d.exercises[x.exerciseId];
      if (e == null) continue;
      for (final m in musclesOf(e)) {
        n[m] = n[m]! + 1;
      }
    }
    // Forearms work along everywhere; listing them as neglected would not help.
    final least = Muscle.values.where((m) => m != Muscle.forearms).toList()
      ..sort((a, b) => n[a] == n[b] ? a.index - b.index : n[a]! - n[b]!);
    return {
      'sets': {for (final m in Muscle.values) m.name: n[m]},
      'least': [
        for (final m in least) {'id': m.name, 'name': _muscle(m), 'n': n[m], 'text': l10n.setsCount(n[m]!)},
      ],
    };
  }

  static String _muscle(Muscle m) => switch (m) {
    Muscle.chest => l10n.muscleChest,
    Muscle.shoulders => l10n.muscleShoulders,
    Muscle.triceps => l10n.muscleTriceps,
    Muscle.biceps => l10n.muscleBiceps,
    Muscle.forearms => l10n.muscleForearms,
    Muscle.abs => l10n.muscleAbs,
    Muscle.obliques => l10n.muscleObliques,
    Muscle.quads => l10n.muscleQuads,
    Muscle.hamstrings => l10n.muscleHamstrings,
    Muscle.glutes => l10n.muscleGlutes,
    Muscle.calves => l10n.muscleCalves,
    Muscle.back => l10n.muscleBack,
    Muscle.traps => l10n.muscleTraps,
    Muscle.lowerBack => l10n.muscleLowerBack,
  };

  // ------------------------------------------------------------- helpers

  static List<Object> _pair(String k, Object v) => [k, v];

  /// The first three stand in a row, the others in the list below.
  static _Json _facts(List<List<Object>> all) => {'facts': all.take(3).toList(), 'more': all.skip(3).take(3).toList()};

  static List<T> _last<T>(List<T> l, int n) => l.length <= n ? l : l.sublist(l.length - n);

  /// "Mon" within a week, else "7 Dec".
  static String _day(_Data d, DateTime day) => day.isSameDay(d.today)
      ? l10n.today
      : d.today.daysUntil(day).abs() < 7
      ? DateFmt.weekdays[day.weekday - 1]
      : DateFmt.dayMonth(day);

  static String _past(_Data d, DateTime day) => _day(d, day.dateOnly);
}

final class _Data {
  _Data({
    required this.now,
    required this.today,
    required this.u,
    required this.profile,
    required this.goal,
    required this.body,
    required this.sessions,
    required this.running,
    required this.entries,
    required this.activities,
    required this.saved,
    required this.schedule,
    required this.workouts,
    required this.exercises,
    required DateTime from,
    required DateTime to,
  }) {
    final days = const BuildDailySummariesUseCase()(
      days: Days.range(from, to),
      entries: entries,
      goal: goal,
      profile: profile,
      body: body,
      sessions: sessions.where((s) => !s.startedAt.isBefore(from)).toList(),
      activities: activities,
    );
    _summaries = {for (final s in days) s.day.dayKey: s};
  }

  final DateTime now;
  final DateTime today;
  final Units u;
  final UserProfile? profile;
  final NutritionGoal? goal;

  /// Oldest first.
  final List<BodyEntry> body;

  /// Finished ones, newest first.
  final List<Session> sessions;
  final Session? running;
  final List<FoodLogEntry> entries;
  final List<ActivityEntry> activities;
  final List<SavedFood> saved;
  final Schedule schedule;
  final List<Workout> workouts;
  final Map<int, Exercise> exercises;
  late final Map<String, DailySummary> _summaries;

  DailySummary summary(DateTime day) => _summaries[day.dayKey] ?? DailySummary(day: day, entries: const []);
}

final widgetSnapshotProvider = Provider(WidgetSnapshotBuilder.new);
