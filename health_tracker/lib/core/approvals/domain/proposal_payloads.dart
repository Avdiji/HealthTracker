import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../schedule/domain/workout_plan_entity.dart';
import '../../sessions/domain/session_entity.dart';
import 'proposal_entity.dart';
import 'record_type.dart';

/// Validation and normalisation of proposal payloads.
///
/// Shared by the `propose_*` tools (input validation), the review UI (editing) and the committer.
/// After [normalize], every documented key exists with the right type, so callers can cast safely.
abstract final class ProposalPayloads {
  static const meals = ['breakfast', 'lunch', 'dinner', 'snack'];
  static const trackingTypes = ['repsWeight', 'reps', 'time', 'distance'];
  static const categories = ['legs', 'push', 'pull', 'core', 'cardio', 'other'];

  /// [byUser] is true only for the payload the user edited and approved in the app. Flags that only the user may
  /// set (a dish's `save`, "keep for later") are dropped from everything else, so the AI can never set them.
  static Map<String, dynamic> normalize(ProposalKind kind, Map<String, dynamic> raw, {bool byUser = false}) =>
      switch (kind) {
        ProposalKind.mealLog => _meal(raw, byUser),
        ProposalKind.exercises => _exercises(raw),
        ProposalKind.workout => _workout(raw, 'workout'),
        ProposalKind.workoutPlan => _plans(raw),
        ProposalKind.sessionLog => _sessions(raw),
        ProposalKind.bodyEntry => _body(raw),
        ProposalKind.intakeTargets => _targets(raw),
        ProposalKind.edit => _changes(raw, isDelete: false),
        ProposalKind.delete => _changes(raw, isDelete: true),
      };

  /// English title and one-line summary, for the AI. The user sees `l10n/proposal_text.dart`.
  static (String, String) describe(ProposalKind kind, Map<String, dynamic> p) {
    switch (kind) {
      case ProposalKind.mealLog:
        final dishes = included(p['dishes']);
        final all = p['dishes'] as List;
        final kcal = dishes.fold<double>(0, (a, d) => a + (d['kcal'] as num));
        final first = (all.first as Map)['name'] as String;
        return (
          '${_cap(p['meal'] as String)} · $first${all.length > 1 ? ' +${all.length - 1}' : ''}',
          'Meal · ${dishes.length} dish${dishes.length == 1 ? '' : 'es'} · ${kcal.round()} kcal',
        );
      case ProposalKind.exercises:
        final ex = included(p['exercises']);
        return (
          ex.length == 1 ? ex.first['name'] as String : '${ex.length} exercises',
          'Exercises · ${ex.map((e) => e['name']).take(3).join(', ')}',
        );
      case ProposalKind.workout:
        return (p['name'] as String, 'Workout · ${(p['exercises'] as List).length} exercises');
      case ProposalKind.workoutPlan:
        final plans = included(p['plans']);
        String name(Map<String, dynamic> i) => i['type'] == 'order' ? 'order' : i['name'] as String;
        return (
          plans.length == 1 ? 'Plan · ${name(plans.single)}' : '${plans.length} plans',
          'Plan · ${plans.map((i) => '${name(i)}: ${_planText(i)}').take(3).join(', ')}',
        );
      case ProposalKind.sessionLog:
        final s = included(p['sessions']);
        return (
          s.length == 1 ? s.first['name'] as String : '${s.length} workouts',
          'Workout log · ${s.length} session${s.length == 1 ? '' : 's'}',
        );
      case ProposalKind.bodyEntry:
        final e = included(p['entries']);
        final w = e.where((x) => x['weight_kg'] != null).map((x) => '${(x['weight_kg'] as num).plain} kg').firstOrNull;
        return (w == null ? 'Body measurements' : 'Weight $w', 'Body · ${e.length} entr${e.length == 1 ? 'y' : 'ies'}');
      case ProposalKind.intakeTargets:
        return ('Targets ${(p['kcal'] as num).round()} kcal', 'Targets · ${(p['protein_g'] as num).round()} g protein');
      case ProposalKind.edit:
      case ProposalKind.delete:
        final verb = kind == ProposalKind.edit ? 'Change' : 'Delete';
        final items = included(p['items']);
        final types = {for (final i in items) RecordType.byId(i['type'])!};
        final what = types.length == 1
            ? items.length == 1
                  ? types.single.label
                  : types.single.plural
            : 'records';
        return (
          items.length == 1 ? '$verb ${items.single['label']}' : '$verb ${items.length} $what',
          items.length == 1
              ? '${_cap(what)} · ${items.single['detail']}'
              : '${items.map((i) => i['label']).take(3).join(', ')}${items.length > 3 ? ' …' : ''}',
        );
    }
  }

  /// Items whose `include` flag is not false (partial approval, F-AP-03).
  static List<Map<String, dynamic>> included(Object? list) =>
      [for (final e in (list as List? ?? const [])) (e as Map).cast<String, dynamic>()]
          .where((e) => e['include'] != false)
          .toList();

  // ---------------------------------------------------------------- kinds

  /// One meal: a list of dishes, each logged as its own entry. Older payloads used "items" with per-100 g values;
  /// they are read the same way.
  static Map<String, dynamic> _meal(Map<String, dynamic> raw, bool byUser) {
    final meal = _enum(raw, 'meal', meals, 'meal log');
    final key = raw['dishes'] == null && raw['items'] != null ? 'items' : 'dishes';
    final dishes = _list(raw, key, 'meal log');
    if (dishes.isEmpty) {
      throw const ValidationException(
        'meal log: "dishes" must not be empty.',
        code: ErrorCode.fieldEmpty,
        args: ['dishes'],
      );
    }
    final day = _day(raw['day'] ?? raw['date']) ?? Days.today;
    final time = raw['time'] == null ? null : _time(raw['time'], 'meal log');
    return {
      'day': day.dayKey,
      'time': time,
      'meal': meal,
      'dishes': [for (var i = 0; i < dishes.length; i++) _dish(dishes[i], 'dishes[$i]', byUser)],
    };
  }

  /// One dish with totals for the amount eaten. Accepts totals (kcal, protein_g, …) or per-100 g values with grams.
  static Map<String, dynamic> _dish(Map<String, dynamic> raw, String where, bool byUser) {
    final name = _str(raw, 'name', where);
    final grams = _optNum(raw['grams']);
    if (grams != null && grams <= 0) {
      throw ValidationException('$where: "grams" must be > 0.', code: ErrorCode.gramsNotPositive);
    }
    double total(String key) {
      final t = raw[key == 'kcal' ? 'kcal' : '${key}_g'];
      if (t is num) return t.toDouble();
      final p = raw['${key}_per_100g'];
      if (p is num && grams != null) return p.toDouble() * grams / 100;
      if (key == 'kcal') {
        throw ValidationException(
          '$where: give "kcal" (or "kcal_per_100g" with "grams").',
          code: ErrorCode.dishKcalMissing,
          args: [_path(where, 'kcal')],
        );
      }
      return 0;
    }

    final values = [total('kcal'), total('protein'), total('carbs'), total('fat')];
    if (values.any((v) => v < 0)) {
      throw ValidationException('$where: values can not be negative.', code: ErrorCode.negativeValues);
    }
    return {
      'name': name,
      'grams': grams,
      'kcal': values[0],
      'protein_g': values[1],
      'carbs_g': values[2],
      'fat_g': values[3],
      'ingredients': _ingredients(raw['ingredients'] ?? raw['note']),
      'include': raw['include'] != false,
      'save': byUser && raw['save'] == true,
    };
  }

  /// Ingredients are kept as plain text only, e.g. "rice ~150 g, chicken ~120 g".
  static String _ingredients(Object? v) => switch (v) {
    final List<Object?> l =>
      l
          .map(
            (e) => e is Map
                ? [e['name'], if (e['grams'] is num) '${(e['grams'] as num).round()} g'].whereType<Object>().join(' ')
                : e?.toString() ?? '',
          )
          .where((s) => s.trim().isNotEmpty)
          .join(', '),
    null => '',
    _ => v.toString().trim(),
  };

  static Map<String, dynamic> _exercise(Map<String, dynamic> raw, String where) => {
    'exercise_id': raw['exercise_id'] is num ? (raw['exercise_id'] as num).toInt() : null,
    'name': _str(raw, 'name', where),
    'muscle_groups': [for (final m in raw['muscle_groups'] as List? ?? const []) m.toString()],
    'equipment': _optStr(raw['equipment']) ?? '',
    'category': categories.contains(raw['category']) ? raw['category'] : 'other',
    'tracking_type': trackingTypes.contains(raw['tracking_type']) ? raw['tracking_type'] : 'repsWeight',
    'notes': _optStr(raw['notes']) ?? '',
  };

  static Map<String, dynamic> _exercises(Map<String, dynamic> raw) {
    final list = _list(raw, 'exercises', 'exercises');
    if (list.isEmpty) {
      throw const ValidationException(
        '"exercises" must not be empty.',
        code: ErrorCode.fieldEmpty,
        args: ['exercises'],
      );
    }
    return {
      'exercises': [
        for (var i = 0; i < list.length; i++)
          {..._exercise(list[i], 'exercises[$i]'), 'include': list[i]['include'] != false},
      ],
    };
  }

  static Map<String, dynamic> _workout(Map<String, dynamic> raw, String where) {
    final list = _list(raw, 'exercises', where);
    if (list.isEmpty) {
      throw ValidationException(
        '$where: "exercises" must not be empty.',
        code: ErrorCode.fieldEmpty,
        args: [_path(where, 'exercises')],
      );
    }
    return {
      'name': _str(raw, 'name', where),
      'notes': _optStr(raw['notes']) ?? '',
      'exercises': [
        for (var i = 0; i < list.length; i++)
          {
            ..._exercise(list[i], '$where.exercises[$i]'),
            'sets': (_optNum(list[i]['sets']) ?? 3).round().clamp(1, 20),
            'reps': _optNum(list[i]['reps'])?.round(),
            'weight_kg': _optNum(list[i]['weight_kg']),
            'duration_sec': _optNum(list[i]['duration_sec'])?.round(),
            'distance': _optNum(list[i]['distance']),
          },
      ],
    };
  }

  static String _planText(Map<String, dynamic> i) => switch (i['type']) {
    'weekdays' => (i['weekdays'] as List).join(' '),
    'interval' => 'every ${i['every_days']} days',
    'order' => (i['order'] as List).map((s) => (s as Map)['rest'] == true ? 'rest' : s['name']).join(' → '),
    _ => 'not planned',
  };

  /// Plans: one item per workout, plus at most one for the order. "before" and "replaces" are added by the app.
  static Map<String, dynamic> _plans(Map<String, dynamic> raw) {
    final list = _list(raw, 'plans', 'plan');
    if (list.isEmpty) {
      throw const ValidationException('"plans" must not be empty.', code: ErrorCode.fieldEmpty, args: ['plans']);
    }
    return {
      'plans': [for (final (i, p) in list.indexed) _plan(p, 'plans[$i]')],
    };
  }

  static Map<String, dynamic> _plan(Map<String, dynamic> raw, String where) {
    final type = _enum(raw, 'type', const ['weekdays', 'interval', 'order', 'none'], where);
    return {
      'include': raw['include'] != false,
      'type': type,
      if (type != 'order') ..._workoutRef(raw, where),
      if (type == 'weekdays') 'weekdays': _weekdays(raw['weekdays'], where),
      if (type == 'interval') 'every_days': _everyDays(raw, where),
      if (type == 'interval' || type == 'order') 'start': (_day(raw['start']) ?? Days.today).dayKey,
      if (type == 'order') ..._order(raw, where),
      if (raw.containsKey('before')) 'before': raw['before'],
      if (raw['replaces'] is List) 'replaces': raw['replaces'],
    };
  }

  static Map<String, dynamic> _workoutRef(Map<String, dynamic> raw, String where) {
    final id = _optNum(raw['workout_id'])?.round();
    return {'workout_id': id, 'name': id == null ? _str(raw, 'name', where) : _optStr(raw['name']) ?? ''};
  }

  static List<String> _weekdays(Object? v, String where) {
    final given = {
      for (final d in v is List ? v : const <Object?>[])
        if ('$d'.trim().length >= 3) '$d'.trim().substring(0, 3).toLowerCase() else '$d',
    };
    if (given.isEmpty) throw ValidationException('$where: give "weekdays".', code: ErrorCode.planNoDay);
    if (!WeekdaysPlan.names.toSet().containsAll(given)) {
      throw ValidationException(
        '$where: "weekdays" must be some of ${WeekdaysPlan.names.join(', ')}.',
        code: ErrorCode.fieldNotOneOf,
        args: [_path(where, 'weekdays'), WeekdaysPlan.names.join(', ')],
      );
    }
    return WeekdaysPlan.names.where(given.contains).toList();
  }

  static int _everyDays(Map<String, dynamic> raw, String where) {
    final n = _num(raw, 'every_days', where).round();
    if (n < 1 || n > IntervalPlan.maxDays) {
      throw ValidationException(
        '$where: "every_days" must be 1 – ${IntervalPlan.maxDays}.',
        code: ErrorCode.fieldOutOfRange,
        args: [_path(where, 'every_days')],
      );
    }
    return n;
  }

  static Map<String, dynamic> _order(Map<String, dynamic> raw, String where) {
    final v = raw['order'];
    final slots = [
      for (final (i, s) in (v is List ? v : const <Object?>[]).indexed)
        if (s is Map && s['rest'] == true || s is String && s.trim().toLowerCase() == 'rest')
          <String, dynamic>{'rest': true}
        else
          _workoutRef(s is Map ? s.cast<String, dynamic>() : {'name': s}, '$where.order[$i]'),
    ];
    if (slots.every((s) => s['rest'] == true)) {
      throw ValidationException('$where: "order" needs at least one workout.', code: ErrorCode.planNoWorkout);
    }
    final next = _optNum(raw['next'])?.round() ?? 0;
    return {'order': slots, 'next': next < 0 || next >= slots.length ? 0 : next};
  }

  static Map<String, dynamic> _sessions(Map<String, dynamic> raw) {
    final list = _list(raw, 'sessions', 'session log');
    if (list.isEmpty) {
      throw const ValidationException('"sessions" must not be empty.', code: ErrorCode.fieldEmpty, args: ['sessions']);
    }
    return {
      'sessions': [
        for (final (i, s) in list.indexed)
          {
            'include': s['include'] != false,
            'name': _optStr(s['name']) ?? Session.defaultName,
            'started_at': _dateTime(s['started_at'] ?? s['date'], 'sessions[$i].started_at').toIso8601String(),
            'notes': _optStr(s['notes']) ?? '',
            'kcal_burned': _optNum(s['kcal_burned']),
            'exercises': [
              for (final (j, e) in _list(s, 'exercises', 'sessions[$i]').indexed)
                {
                  ..._exercise(e, 'sessions[$i].exercises[$j]'),
                  'sets': [
                    for (final set in _list(e, 'sets', 'sessions[$i].exercises[$j]'))
                      {
                        'weight_kg': _optNum(set['weight_kg']),
                        'reps': _optNum(set['reps'])?.round(),
                        'duration_sec': _optNum(set['duration_sec'])?.round(),
                        'distance': _optNum(set['distance']),
                      },
                  ],
                },
            ],
          },
      ],
    };
  }

  static Map<String, dynamic> _body(Map<String, dynamic> raw) {
    final list = raw['entries'] is List ? _list(raw, 'entries', 'body') : [raw];
    final out = <Map<String, dynamic>>[];
    for (final (i, e) in list.indexed) {
      final m = {
        'include': e['include'] != false,
        'date': (_day(e['date']) ?? Days.today).dayKey,
        'weight_kg': _optNum(e['weight_kg']),
        'waist_cm': _optNum(e['waist_cm']),
        'chest_cm': _optNum(e['chest_cm']),
        'arm_cm': _optNum(e['arm_cm']),
        'hips_cm': _optNum(e['hips_cm']),
        'note': _optStr(e['note']) ?? '',
      };
      if (['weight_kg', 'waist_cm', 'chest_cm', 'arm_cm', 'hips_cm'].every((k) => m[k] == null)) {
        throw ValidationException('entries[$i]: give at least one value.', code: ErrorCode.valueMissing);
      }
      out.add(m);
    }
    return {'entries': out};
  }

  static Map<String, dynamic> _targets(Map<String, dynamic> raw) {
    final kcal = _num(raw, 'kcal', 'targets');
    final protein = _num(raw, 'protein_g', 'targets');
    if (kcal < 800 || kcal > 8000) {
      throw const ValidationException('targets: "kcal" must be 800 – 8000.', code: ErrorCode.kcalTargetRange);
    }
    return {
      'kcal': kcal,
      'protein_g': protein,
      'carbs_g': _optNum(raw['carbs_g']),
      'rationale': _optStr(raw['rationale']) ?? '',
    };
  }

  // ---------------------------------------------------------------- existing records

  /// Type and id of an existing record.
  static (RecordType, int) recordRef(Map<String, dynamic> raw, String where) {
    final type = RecordType.byId(raw['type']);
    if (type == null) {
      throw ValidationException(
        '$where: "type" must be one of ${RecordType.values.map((t) => t.id).join(', ')}.',
        code: ErrorCode.fieldNotOneOf,
        args: [_path(where, 'type'), RecordType.values.map((t) => t.id).join(', ')],
      );
    }
    final id = raw['id'] is int ? raw['id'] as int : _optNum(raw['id'])?.round();
    if (id == null) {
      throw ValidationException(
        '$where: "id" must be a number.',
        code: ErrorCode.fieldNotNumber,
        args: [_path(where, 'id')],
      );
    }
    return (type, id);
  }

  /// Payload of an edit or deletion, built by `BuildRecordChangeUseCase`. The user can only leave items out.
  static Map<String, dynamic> _changes(Map<String, dynamic> raw, {required bool isDelete}) {
    final items = _list(raw, 'items', 'changes');
    if (items.isEmpty) {
      throw const ValidationException('"items" must not be empty.', code: ErrorCode.fieldEmpty, args: ['items']);
    }
    return {
      'rationale': ?_optStr(raw['rationale']),
      'items': [
        for (final (i, e) in items.indexed)
          () {
            final (type, id) = recordRef(e, 'items[$i]');
            if (e['before'] is! Map) {
              throw ValidationException(
                'items[$i]: "before" is missing.',
                code: ErrorCode.fieldMissing,
                args: ['items[$i].before'],
              );
            }
            return {
              'include': e['include'] != false,
              'type': type.id,
              'id': id,
              'label': _str(e, 'label', 'items[$i]'),
              'detail': _optStr(e['detail']) ?? '',
              'effect': _optStr(e['effect']) ?? '',
              'before': e['before'],
              if (!isDelete) 'set': recordFields(type, e['set'], 'items[$i].set'),
            };
          }(),
      ],
    };
  }

  /// Checks the fields to change on a record. Unknown fields are refused, so the AI notices instead of the user.
  static Map<String, dynamic> recordFields(RecordType type, Object? raw, String where) {
    if (raw is! Map) {
      throw ValidationException(
        '$where must be an object with the fields to change.',
        code: ErrorCode.fieldMissing,
        args: [where],
      );
    }
    final m = raw.cast<String, dynamic>();
    double amount(String k, {double min = 0, double max = 100000}) {
      final v = _num(m, k, where);
      if (v < min || v > max) {
        throw ValidationException(
          '$where: "$k" is out of range.',
          code: ErrorCode.fieldOutOfRange,
          args: [_path(where, k)],
        );
      }
      return v;
    }

    String text(String k) => _optStr(m[k]) ?? '';
    String day(String k) =>
        (_day(m[k]) ??
                (throw ValidationException(
                  '$where: "$k" can not be empty.',
                  code: ErrorCode.fieldEmpty,
                  args: [_path(where, k)],
                )))
            .dayKey;

    final out = <String, dynamic>{};
    for (final k in m.keys) {
      out[k] = switch ((type, k)) {
        (_, 'name') when type != RecordType.bodyEntry => _str(m, k, where),
        (RecordType.foodEntry || RecordType.activity, 'day') => day(k),
        (RecordType.foodEntry, 'time') => _time(m[k], where),
        (RecordType.foodEntry, 'meal') => _enum(m, k, meals, where),
        (RecordType.foodEntry, 'grams') => m[k] == null ? null : amount(k, min: 0.1),
        (RecordType.foodEntry, 'kcal' || 'protein_g' || 'carbs_g' || 'fat_g') => amount(k),
        (RecordType.activity, 'kcal') => amount(k),
        (RecordType.foodEntry || RecordType.bodyEntry, 'note') => text(k),
        (RecordType.exercise || RecordType.workout || RecordType.session, 'notes') => text(k),
        (RecordType.exercise, 'equipment') => text(k),
        (RecordType.exercise, 'category') => _enum(m, k, categories, where),
        (RecordType.exercise, 'muscle_groups') => [for (final g in m[k] as List? ?? const []) g.toString()],
        (RecordType.workout, 'exercises') => _workout({'name': 'x', 'exercises': m[k]}, where)['exercises'],
        (RecordType.session, 'started_at') => _dateTime(m[k], '$where.started_at').toIso8601String(),
        (RecordType.session, 'kcal_burned') => m[k] == null ? null : amount(k),
        (RecordType.session, 'exercises') => _sessionExercises(m, where),
        (RecordType.bodyEntry, 'weight_kg' || 'waist_cm' || 'chest_cm' || 'arm_cm' || 'hips_cm') =>
          m[k] == null ? null : amount(k, min: 1, max: 500),
        _ => throw ValidationException(
          '$where: "$k" can not be changed on a ${type.id}.',
          code: ErrorCode.fieldFixed,
          args: [_path(where, k)],
        ),
      };
    }
    return out;
  }

  static List<Map<String, dynamic>> _sessionExercises(Map<String, dynamic> m, String where) {
    final list =
        ((_sessions({
                      'sessions': [
                        {'started_at': '2000-01-01', 'exercises': m['exercises']},
                      ],
                    })['sessions']
                    as List)
                .single
            as Map<String, dynamic>)['exercises'];
    final out = (list as List).cast<Map<String, dynamic>>();
    if (out.isEmpty || out.any((e) => (e['sets'] as List).isEmpty)) {
      throw ValidationException('$where: every exercise needs at least one set.', code: ErrorCode.exerciseSetsMissing);
    }
    return out;
  }

  // ---------------------------------------------------------------- helpers

  /// Path of a field for the user: "dishes[0].kcal", or just the field at the top level.
  static String _path(String where, String key) => where.contains('[') ? '$where.$key' : key;

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String _str(Map<String, dynamic> m, String key, String where) {
    final v = _optStr(m[key]);
    if (v == null) {
      throw ValidationException('$where: "$key" is required.', code: ErrorCode.fieldMissing, args: [_path(where, key)]);
    }
    return v;
  }

  static String? _optStr(Object? v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static double _num(Map<String, dynamic> m, String key, String where) {
    final v = _optNum(m[key]);
    if (v == null) {
      throw ValidationException(
        '$where: "$key" must be a number.',
        code: ErrorCode.fieldNotNumber,
        args: [_path(where, key)],
      );
    }
    return v;
  }

  static double? _optNum(Object? v) => switch (v) {
    final num n => n.toDouble(),
    final String s => parseNum(s),
    _ => null,
  };

  static String _enum(Map<String, dynamic> m, String key, List<String> allowed, String where) {
    final v = m[key]?.toString().toLowerCase();
    if (v == null || !allowed.contains(v)) {
      throw ValidationException(
        '$where: "$key" must be one of ${allowed.join(', ')}.',
        code: ErrorCode.fieldNotOneOf,
        args: [_path(where, key), allowed.join(', ')],
      );
    }
    return v;
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> m, String key, String where, {bool required = true}) {
    final v = m[key];
    if (v == null && !required) return [];
    if (v is! List) {
      throw ValidationException(
        '$where: "$key" must be a list.',
        code: ErrorCode.fieldNotList,
        args: [_path(where, key)],
      );
    }
    return [
      for (final e in v)
        if (e is Map)
          e.cast<String, dynamic>()
        else
          throw ValidationException(
            '$where: "$key" must contain objects.',
            code: ErrorCode.fieldNotList,
            args: [_path(where, key)],
          ),
    ];
  }

  static DateTime? _day(Object? v) {
    if (v == null) return null;
    final d = DateTime.tryParse(v.toString());
    if (d == null) {
      throw ValidationException('Invalid date "$v", use YYYY-MM-DD.', code: ErrorCode.fieldNotDate, args: ['$v']);
    }
    return d.dateOnly;
  }

  static DateTime _dateTime(Object? v, String where) {
    final d = v == null ? null : DateTime.tryParse(v.toString());
    if (d == null) {
      throw ValidationException(
        '$where: invalid date/time "$v", use ISO 8601.',
        code: ErrorCode.fieldNotDate,
        args: ['${v ?? '–'}'],
      );
    }
    return d.isUtc ? d.toLocal() : d;
  }

  static String _time(Object? v, String where) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(v.toString());
    if (m == null) {
      throw ValidationException(
        '$where: "time" must be HH:mm.',
        code: ErrorCode.fieldNotTime,
        args: [_path(where, 'time')],
      );
    }
    final h = int.parse(m.group(1)!), min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) {
      throw ValidationException(
        '$where: "time" must be HH:mm.',
        code: ErrorCode.fieldNotTime,
        args: [_path(where, 'time')],
      );
    }
    return '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
  }
}

extension on Iterable<String> {
  String? get firstOrNull => isEmpty ? null : first;
}
