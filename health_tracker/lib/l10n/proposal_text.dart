import '../core/approvals/domain/commit_result.dart';
import '../core/approvals/domain/proposal_entity.dart';
import '../core/approvals/domain/proposal_payloads.dart';
import '../core/approvals/domain/record_type.dart';
import '../core/body/domain/body_entry_entity.dart';
import '../core/exercises/domain/exercise_entity.dart';
import '../core/imports/domain/import_kind.dart';
import '../core/nutrition/domain/food_log_entry_entity.dart';
import '../core/schedule/domain/plan_json.dart';
import '../core/schedule/domain/workout_plan_entity.dart';
import '../core/sessions/domain/session_entity.dart';
import '../utils/extensions/num_ext.dart';
import 'date_fmt.dart';
import 'l10n.dart';
import 'labels.dart';

/// Proposals in the current language. Always built from the payload: the title and summary stored with a proposal are
/// the English ones the AI gets to see.
extension ProposalText on Proposal {
  String get displayTitle => describeProposal(kind, payload).$1;
  String get displaySummary => describeProposal(kind, payload).$2;

  /// The dishes of a meal: "Pasta +1".
  String get dishTitle => _dishes(payload);
}

String _dishes(Map<String, dynamic> p) {
  final all = p['dishes'] as List;
  return '${(all.first as Map)['name']}${all.length > 1 ? ' +${all.length - 1}' : ''}';
}

/// Title and one-line summary for the inbox.
(String, String) describeProposal(ProposalKind kind, Map<String, dynamic> p) {
  switch (kind) {
    case ProposalKind.mealLog:
      final dishes = ProposalPayloads.included(p['dishes']);
      final kcal = dishes.fold<double>(0, (a, d) => a + (d['kcal'] as num));
      return (
        '${Meal.values.byName(p['meal'] as String).label} · ${_dishes(p)}',
        '${kind.label} · ${l10n.dishesCount(dishes.length)} · ${l10n.kcalValue(kcal.grouped)}',
      );
    case ProposalKind.exercises:
      final ex = ProposalPayloads.included(p['exercises']);
      return (
        ex.length == 1 ? ex.first['name'] as String : l10n.exercisesCount(ex.length),
        '${kind.label} · ${ex.map((e) => e['name']).take(3).join(', ')}',
      );
    case ProposalKind.workout:
      return (p['name'] as String, '${kind.label} · ${l10n.exercisesCount((p['exercises'] as List).length)}');
    case ProposalKind.workoutPlan:
      final plans = ProposalPayloads.included(p['plans']);
      return (
        plans.length == 1 ? l10n.planOf(planLabel(plans.single)) : l10n.plansCount(plans.length),
        '${kind.label} · ${plans.map((i) => '${planLabel(i)}: ${planText(i)}').take(3).join(' · ')}',
      );
    case ProposalKind.sessionLog:
      final s = ProposalPayloads.included(p['sessions']);
      return (
        s.length == 1 ? sessionName(Session.nameOf(s.first)) : l10n.workoutsCount(s.length),
        '${kind.label} · ${l10n.workoutsCount(s.length)}',
      );
    case ProposalKind.bodyEntry:
      final e = ProposalPayloads.included(p['entries']);
      final w = e
          .where((x) => x['weight_kg'] != null)
          .map((x) => l10n.kgValue((x['weight_kg'] as num).trim))
          .firstOrNull;
      return (
        w == null ? l10n.bodyMeasurements : l10n.weightValue(w),
        '${kind.label} · ${l10n.entriesCount(e.length)}',
      );
    case ProposalKind.intakeTargets:
      return (
        l10n.targetsValue(l10n.kcalValue((p['kcal'] as num).grouped)),
        '${kind.label} · ${l10n.gramsProtein('${(p['protein_g'] as num).round()}')}',
      );
    case ProposalKind.edit:
    case ProposalKind.delete:
      final items = ProposalPayloads.included(p['items']);
      final types = {for (final i in items) RecordType.byId(i['type'])!};
      final what = items.length == 1
          ? recordLabel(items.single)
          : types.length == 1
          ? l10n.recordKindCount(types.single.name, items.length)
          : l10n.recordsCount(items.length);
      return (
        kind == ProposalKind.edit ? l10n.changeThing(what) : l10n.deleteThing(what),
        items.length == 1
            ? [l10n.recordKind(types.single.name), _recordInfo(items.single)].where((x) => x.isNotEmpty).join(' · ')
            : '${items.map(recordLabel).take(3).join(', ')}${items.length > 3 ? ' …' : ''}',
      );
  }
}

/// What an item of a plan proposal is about: a workout, or the order.
String planLabel(Map<String, dynamic> item) => item['type'] == 'order' ? l10n.planOrder : item['name'] as String;

/// "Mon, Thu" / "Push → Pull → Rest day" / "Off"
String planText(Map<String, dynamic> item) {
  final plan = planFromPayload(item);
  return plan is WorkoutOrder ? orderLine(plan) : planSummary(plan);
}

/// The plan an item replaces; null when there is none.
String? planBefore(Map<String, dynamic> item) {
  final before = item['before'];
  if (before is! Map) return null;
  final plan = planFromPayload(before.cast<String, dynamic>());
  return plan is WorkoutOrder && item['type'] == 'order' ? orderLine(plan) : planSummary(plan);
}

// ---------------------------------------------------------------- changes and deletions

/// Name of the record of a change item.
String recordLabel(Map<String, dynamic> item) {
  final before = item['before'];
  return item['type'] == RecordType.bodyEntry.id && before is Map && before['date'] != null
      ? l10n.bodyOn(DateFmt.dayKey(before['date']))
      : item['type'] == RecordType.session.id
      ? sessionName(item['label'] as String)
      : item['label'] as String;
}

/// The line below the name: "Mon, 7 Dec · Lunch · 640 kcal". Records without details show what they are.
String recordDetail(Map<String, dynamic> item) {
  final info = _recordInfo(item);
  return info.isEmpty ? l10n.recordKind(RecordType.byId(item['type'])!.name) : info;
}

String _recordInfo(Map<String, dynamic> item) {
  final r = item['before'] as Map;
  String? kcal() => r['kcal'] is num ? l10n.kcalValue((r['kcal'] as num).grouped) : null;
  final day = r['day'] == null ? null : DateFmt.dayKey(r['day']);
  return [
    ...switch (RecordType.byId(item['type'])!) {
      RecordType.foodEntry => [day, Meal.values.asNameMap()[r['meal']]?.label, kcal()],
      RecordType.exercise => const <String?>[],
      RecordType.workout => [if (r['exercises'] is List) l10n.exercisesCount((r['exercises'] as List).length)],
      RecordType.session => [
        if (r['started_at'] != null) DateFmt.dayKey(r['started_at']),
        if (r['sets'] is int) l10n.setsCount(r['sets'] as int),
      ],
      RecordType.bodyEntry => [
        if (r['weight_kg'] is num) l10n.kgValue((r['weight_kg'] as num).trim),
        for (final m in Measure.values.skip(1))
          if (r['${m.name}_cm'] is num)
            '${l10n.measureInline(m.name)} ${l10n.cmValue((r['${m.name}_cm'] as num).trim)}',
      ],
    },
  ].whereType<String>().join(' · ');
}

/// What goes along with a deletion; empty when nothing does.
String recordEffect(Map<String, dynamic> item) {
  final r = item['before'] as Map;
  final sets = r['logged_sets'], sessions = r['logged_in'], workouts = r['used_in'];
  if (item['type'] != RecordType.exercise.id || sets is! int || sessions is! int || workouts is! int) {
    return item['effect'] as String? ?? '';
  }
  if (item['set'] != null) return '';
  return [
    if (sets > 0) l10n.effectSets(l10n.setsCount(sets), l10n.workoutsCount(sessions)),
    if (workouts > 0) l10n.effectWorkouts(workouts),
  ].join(' ');
}

/// One changed field, ready to show: "Energy (kcal)", "350", "420".
typedef FieldChange = ({String label, String before, String after});

/// The field changes of one edit item.
List<FieldChange> describeChanges(Map<String, dynamic> item) {
  final before = item['before'] as Map, set = item['set'] as Map? ?? const {};
  return [
    for (final e in set.entries)
      (label: _fieldLabel('${e.key}'), before: _show(e.key, before[e.key]), after: _show(e.key, e.value)),
  ];
}

String _fieldLabel(String key) => switch (key) {
  'day' => l10n.day,
  'time' => l10n.fieldTime,
  'meal' => l10n.fieldMeal,
  'name' => l10n.name,
  'grams' => l10n.fieldAmountG,
  'kcal' => l10n.fieldEnergyKcal,
  'protein_g' => l10n.fieldProteinG,
  'carbs_g' => l10n.fieldCarbsG,
  'fat_g' => l10n.fieldFatG,
  'note' => l10n.fieldNote,
  'notes' => l10n.notes,
  'muscle_groups' => l10n.fieldMuscles,
  'equipment' => l10n.equipment,
  'category' => l10n.category,
  'exercises' => l10n.exercises,
  'started_at' => l10n.fieldStart,
  'kcal_burned' => l10n.fieldBurnedKcal,
  'weight_kg' => l10n.fieldWithUnit(l10n.weight, l10n.unitKg),
  'waist_cm' => l10n.fieldWithUnit(l10n.measureWaist, l10n.unitCm),
  'chest_cm' => l10n.fieldWithUnit(l10n.measureChest, l10n.unitCm),
  'arm_cm' => l10n.fieldWithUnit(l10n.measureArm, l10n.unitCm),
  'hips_cm' => l10n.fieldWithUnit(l10n.measureHips, l10n.unitCm),
  _ => key,
};

String _show(Object? key, Object? v) => switch (v) {
  null || '' => '–',
  final num n => n.trim,
  final List<Object?> l when l.isEmpty => '–',
  final List<Object?> l when key == 'exercises' => l.map((e) => _exercise(e! as Map)).join('\n'),
  final List<Object?> l => l.join(', '),
  final String s when key == 'day' => DateFmt.dayKey(s),
  final String s when key == 'meal' => Meal.values.asNameMap()[s]?.label ?? s,
  final String s when key == 'category' => ExerciseCategory.values.asNameMap()[s]?.label ?? s,
  final String s when key == 'started_at' => _dateTime(s),
  _ => '$v',
};

String _dateTime(String s) {
  final d = DateTime.tryParse(s);
  return d == null ? s : '${DateFmt.dayLong(d)} ${DateFmt.time(d)}';
}

/// "Squat 3 × 5 · 100 kg" for a workout, "Squat 100×5, 105×5" for a logged one.
String _exercise(Map<Object?, Object?> e) {
  final sets = e['sets'];
  if (sets is List) return '${e['name']} ${sets.map((s) => _set(s as Map)).join(', ')}';
  final amount =
      e['reps'] ??
      (e['duration_sec'] != null ? l10n.secondsValue('${e['duration_sec']}') : null) ??
      _km(e['distance']) ??
      '–';
  final weight = e['weight_kg'] as num?;
  return '${e['name']} $sets × $amount${weight == null ? '' : ' · ${l10n.kgValue(weight.trim)}'}';
}

String _set(Map<Object?, Object?> s) {
  final weight = s['weight_kg'] as num?, reps = s['reps'];
  if (weight != null) return '${weight.trim}×${reps ?? 0}';
  if (reps != null) return '$reps';
  return s['duration_sec'] != null ? l10n.secondsValue('${s['duration_sec']}') : _km(s['distance']) ?? '–';
}

String? _km(Object? v) => v is num ? l10n.kmValue(v.trim) : null;

// ---------------------------------------------------------------- results and imports

/// Confirmation after an approval or import: "Logged 2 dishes to lunch".
String commitMessage(CommitResult r) {
  final n = r.count;
  String what() => r.record == null ? l10n.recordsCount(n) : recordLabel(r.record!);
  return switch (r.kind) {
    ProposalKind.mealLog => _kept(l10n.commitMeal(n, l10n.toMeal(r.meal!.name)), r.savedForLater),
    ProposalKind.exercises => l10n.commitExercises(n),
    ProposalKind.workout => l10n.commitWorkout(r.name ?? ''),
    ProposalKind.workoutPlan => l10n.commitPlans(n),
    ProposalKind.sessionLog => l10n.commitSessions(n),
    ProposalKind.bodyEntry => l10n.commitBody(n),
    ProposalKind.intakeTargets => l10n.commitTargets,
    ProposalKind.edit => l10n.commitChanged(what()),
    ProposalKind.delete => l10n.commitDeleted(what()),
  };
}

String _kept(String text, int kept) => kept == 0 ? text : l10n.commitKept(text, kept);

extension ParsedImportText on ParsedImport {
  /// "Workout log (CSV)"
  String get label => '${kind == ProposalKind.bodyEntry ? l10n.bodyMeasurements : kind.label} ($format)';

  List<String> get warningTexts => [
    if (skippedRows > 0) l10n.warnSkippedRows(skippedRows),
    if (hasPounds) l10n.warnPounds,
  ];
}
