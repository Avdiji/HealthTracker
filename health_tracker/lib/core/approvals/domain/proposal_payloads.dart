import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import 'proposal_entity.dart';

/// Validation and normalisation of proposal payloads.
///
/// Shared by the MCP `propose_*` tools (input validation), the review UI (editing) and the committer.
/// After [normalize], every documented key exists with the right type, so callers can cast safely.
abstract final class ProposalPayloads {
  static const meals = ['breakfast', 'lunch', 'dinner', 'snack'];
  static const trackingTypes = ['repsWeight', 'reps', 'time', 'distance'];
  static const categories = ['legs', 'push', 'pull', 'core', 'cardio', 'other'];

  static Map<String, dynamic> normalize(ProposalKind kind, Map<String, dynamic> raw) => switch (kind) {
    ProposalKind.mealLog => _meal(raw),
    ProposalKind.food => _food(raw, 'food'),
    ProposalKind.dish => _dish(raw),
    ProposalKind.exercises => _exercises(raw),
    ProposalKind.workout => _workout(raw, 'workout'),
    ProposalKind.plan => _plan(raw),
    ProposalKind.sessionLog => _sessions(raw),
    ProposalKind.bodyEntry => _body(raw),
    ProposalKind.intakeTargets => _targets(raw),
  };

  /// Title and one-line summary for the inbox.
  static (String, String) describe(ProposalKind kind, Map<String, dynamic> p) {
    switch (kind) {
      case ProposalKind.mealLog:
        final items = included(p['items']);
        final kcal = items.fold<double>(0, (a, i) => a + itemKcal(i));
        final meal = _cap(p['meal'] as String);
        return (
          '$meal · ${p['title']}',
          'Meal · ${items.length} item${items.length == 1 ? '' : 's'} · ${kcal.grouped} kcal',
        );
      case ProposalKind.food:
        return (p['name'] as String, 'Food · ${(p['kcal_per_100g'] as num).grouped} kcal / 100 g');
      case ProposalKind.dish:
        return (
          p['name'] as String,
          'Dish · ${(p['ingredients'] as List).length} ingredients · ${(p['servings'] as num).trim} servings',
        );
      case ProposalKind.exercises:
        final ex = included(p['exercises']);
        return (
          ex.length == 1 ? ex.first['name'] as String : '${ex.length} exercises',
          'Exercises · ${ex.map((e) => e['name']).take(3).join(', ')}',
        );
      case ProposalKind.workout:
        return (p['name'] as String, 'Workout · ${(p['exercises'] as List).length} exercises');
      case ProposalKind.plan:
        final days = (p['days'] as List).length;
        return (p['name'] as String, 'Plan · $days days a week · ${p['weeks']} wk');
      case ProposalKind.sessionLog:
        final s = included(p['sessions']);
        return (
          s.length == 1 ? s.first['name'] as String : '${s.length} workouts',
          'Workout log · ${s.length} session${s.length == 1 ? '' : 's'}',
        );
      case ProposalKind.bodyEntry:
        final e = included(p['entries']);
        final w = e.where((x) => x['weight_kg'] != null).map((x) => '${(x['weight_kg'] as num).trim} kg').firstOrNull;
        return (w == null ? 'Body measurements' : 'Weight $w', 'Body · ${e.length} entr${e.length == 1 ? 'y' : 'ies'}');
      case ProposalKind.intakeTargets:
        return ('Targets ${(p['kcal'] as num).grouped} kcal', 'Targets · ${(p['protein_g'] as num).round()} g protein');
    }
  }

  /// Items whose `include` flag is not false (partial approval, F-AP-03).
  static List<Map<String, dynamic>> included(Object? list) =>
      [for (final e in (list as List? ?? const [])) (e as Map).cast<String, dynamic>()]
          .where((e) => e['include'] != false)
          .toList();

  static double itemKcal(Map<String, dynamic> i) => (i['kcal_per_100g'] as num) * (i['grams'] as num) / 100;
  static double itemMacro(Map<String, dynamic> i, String key) =>
      (i['${key}_per_100g'] as num) * (i['grams'] as num) / 100;

  // ---------------------------------------------------------------- kinds

  static Map<String, dynamic> _meal(Map<String, dynamic> raw) {
    final meal = _enum(raw, 'meal', meals, 'meal log');
    final items = _list(raw, 'items', 'meal log');
    if (items.isEmpty) throw const ValidationException('meal log: "items" must not be empty.');
    final day = _day(raw['day'] ?? raw['date']) ?? Days.today;
    final time = raw['time'] == null ? null : _time(raw['time'], 'meal log');
    return {
      'day': day.dayKey,
      'time': time,
      'meal': meal,
      'title': _optStr(raw['title']) ?? (items.first['name']?.toString() ?? _cap(meal)),
      'items': [for (var i = 0; i < items.length; i++) _item(items[i], 'items[$i]')],
    };
  }

  /// A food amount. Accepts per-100 g values or totals for the amount (kcal, protein_g, …).
  static Map<String, dynamic> _item(Map<String, dynamic> raw, String where) {
    final name = _str(raw, 'name', where);
    final grams = _num(raw, 'grams', where);
    if (grams <= 0) throw ValidationException('$where: "grams" must be > 0.');
    double per(String key) {
      final p = raw['${key}_per_100g'];
      if (p is num) return p.toDouble();
      final total = raw[key == 'kcal' ? 'kcal' : '${key}_g'];
      if (total is num) return total.toDouble() * 100 / grams;
      if (key == 'kcal') throw ValidationException('$where: give "kcal_per_100g" or "kcal".');
      return 0;
    }

    return {
      'name': name,
      'grams': grams,
      'kcal_per_100g': per('kcal'),
      'protein_per_100g': per('protein'),
      'carbs_per_100g': per('carbs'),
      'fat_per_100g': per('fat'),
      'food_id': raw['food_id'] is num ? (raw['food_id'] as num).toInt() : null,
      'include': raw['include'] != false,
    };
  }

  static Map<String, dynamic> _food(Map<String, dynamic> raw, String where) {
    final servings = <Map<String, dynamic>>[];
    for (final s in raw['servings'] as List? ?? const []) {
      final m = (s as Map).cast<String, dynamic>();
      servings.add({'label': _str(m, 'label', '$where.servings'), 'grams': _num(m, 'grams', '$where.servings')});
    }
    return {
      'name': _str(raw, 'name', where),
      'brand': _optStr(raw['brand']) ?? '',
      'barcode': _optStr(raw['barcode']),
      'kcal_per_100g': _num(raw, 'kcal_per_100g', where),
      'protein_per_100g': _optNum(raw['protein_per_100g']) ?? 0,
      'carbs_per_100g': _optNum(raw['carbs_per_100g']) ?? 0,
      'fat_per_100g': _optNum(raw['fat_per_100g']) ?? 0,
      'servings': servings,
    };
  }

  static Map<String, dynamic> _dish(Map<String, dynamic> raw) {
    final ings = _list(raw, 'ingredients', 'dish');
    if (ings.isEmpty) throw const ValidationException('dish: "ingredients" must not be empty.');
    final servings = _optNum(raw['servings']) ?? 1;
    if (servings <= 0) throw const ValidationException('dish: "servings" must be > 0.');
    return {
      'name': _str(raw, 'name', 'dish'),
      'servings': servings,
      'notes': _optStr(raw['notes']) ?? '',
      'ingredients': [for (var i = 0; i < ings.length; i++) _item(ings[i], 'ingredients[$i]')],
    };
  }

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
    if (list.isEmpty) throw const ValidationException('"exercises" must not be empty.');
    return {
      'exercises': [
        for (var i = 0; i < list.length; i++)
          {..._exercise(list[i], 'exercises[$i]'), 'include': list[i]['include'] != false},
      ],
    };
  }

  static Map<String, dynamic> _workout(Map<String, dynamic> raw, String where) {
    final list = _list(raw, 'exercises', where);
    if (list.isEmpty) throw ValidationException('$where: "exercises" must not be empty.');
    return {
      'name': _str(raw, 'name', where),
      'notes': _optStr(raw['notes']) ?? '',
      'default_rest_sec': (_optNum(raw['default_rest_sec']) ?? 120).round(),
      'exercises': [
        for (var i = 0; i < list.length; i++)
          {
            ..._exercise(list[i], '$where.exercises[$i]'),
            'sets': (_optNum(list[i]['sets']) ?? 3).round().clamp(1, 20),
            'reps': _optNum(list[i]['reps'])?.round(),
            'weight_kg': _optNum(list[i]['weight_kg']),
            'duration_sec': _optNum(list[i]['duration_sec'])?.round(),
            'distance': _optNum(list[i]['distance']),
            'rest_sec': _optNum(list[i]['rest_sec'])?.round(),
          },
      ],
    };
  }

  static Map<String, dynamic> _plan(Map<String, dynamic> raw) {
    final workouts = [
      for (final (i, w) in _list(raw, 'workouts', 'plan', required: false).indexed) _workout(w, 'plan.workouts[$i]'),
    ];
    final days = _list(raw, 'days', 'plan');
    if (days.isEmpty) throw const ValidationException('plan: "days" must not be empty.');
    final weeks = (_optNum(raw['weeks']) ?? 8).round();
    if (weeks < 1 || weeks > 52) throw const ValidationException('plan: "weeks" must be 1 – 52.');
    final start = _day(raw['start_date']) ?? Days.today.addDays((8 - Days.today.weekday) % 7);
    return {
      'name': _str(raw, 'name', 'plan'),
      'goal': _optStr(raw['goal']) ?? '',
      'weeks': weeks,
      'start_date': start.dayKey,
      'make_active': raw['make_active'] != false,
      'workouts': workouts,
      'days': [
        for (final (i, d) in days.indexed)
          () {
            final wd = (_num(d, 'weekday', 'plan.days[$i]')).round();
            if (wd < 1 || wd > 7) throw ValidationException('plan.days[$i]: "weekday" must be 1 (Mon) – 7 (Sun).');
            final id = d['workout_id'] is num ? (d['workout_id'] as num).toInt() : null;
            final name = _optStr(d['workout']);
            // A name matches one of "workouts" or an existing template at approval time.
            if (id == null && name == null) {
              throw ValidationException('plan.days[$i]: give "workout" (name) or "workout_id".');
            }
            return {
              'weekday': wd,
              'workout_id': id,
              'workout': name,
              'time': d['time'] == null ? null : _time(d['time'], 'plan.days[$i]'),
            };
          }(),
      ],
    };
  }

  static Map<String, dynamic> _sessions(Map<String, dynamic> raw) {
    final list = _list(raw, 'sessions', 'session log');
    if (list.isEmpty) throw const ValidationException('"sessions" must not be empty.');
    return {
      'sessions': [
        for (final (i, s) in list.indexed)
          {
            'include': s['include'] != false,
            'name': _optStr(s['name']) ?? 'Workout',
            'started_at': _dateTime(s['started_at'] ?? s['date'], 'sessions[$i].started_at').toIso8601String(),
            'duration_min': (_optNum(s['duration_min']) ?? 60).round(),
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
        throw ValidationException('entries[$i]: give at least one value.');
      }
      out.add(m);
    }
    return {'entries': out};
  }

  static Map<String, dynamic> _targets(Map<String, dynamic> raw) {
    final kcal = _num(raw, 'kcal', 'targets');
    final protein = _num(raw, 'protein_g', 'targets');
    if (kcal < 800 || kcal > 8000) throw const ValidationException('targets: "kcal" must be 800 – 8000.');
    return {
      'kcal': kcal,
      'protein_g': protein,
      'carbs_g': _optNum(raw['carbs_g']),
      'rationale': _optStr(raw['rationale']) ?? '',
    };
  }

  // ---------------------------------------------------------------- helpers

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String _str(Map<String, dynamic> m, String key, String where) {
    final v = _optStr(m[key]);
    if (v == null) throw ValidationException('$where: "$key" is required.');
    return v;
  }

  static String? _optStr(Object? v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static double _num(Map<String, dynamic> m, String key, String where) {
    final v = _optNum(m[key]);
    if (v == null) throw ValidationException('$where: "$key" must be a number.');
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
      throw ValidationException('$where: "$key" must be one of ${allowed.join(', ')}.');
    }
    return v;
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> m, String key, String where, {bool required = true}) {
    final v = m[key];
    if (v == null && !required) return [];
    if (v is! List) throw ValidationException('$where: "$key" must be a list.');
    return [
      for (final e in v)
        if (e is Map) e.cast<String, dynamic>() else throw ValidationException('$where: "$key" must contain objects.'),
    ];
  }

  static DateTime? _day(Object? v) {
    if (v == null) return null;
    final d = DateTime.tryParse(v.toString());
    if (d == null) throw ValidationException('Invalid date "$v", use YYYY-MM-DD.');
    return d.dateOnly;
  }

  static DateTime _dateTime(Object? v, String where) {
    final d = v == null ? null : DateTime.tryParse(v.toString());
    if (d == null) throw ValidationException('$where: invalid date/time "$v", use ISO 8601.');
    return d.isUtc ? d.toLocal() : d;
  }

  static String _time(Object? v, String where) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(v.toString());
    if (m == null) throw ValidationException('$where: "time" must be HH:mm.');
    final h = int.parse(m.group(1)!), min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) throw ValidationException('$where: "time" must be HH:mm.');
    return '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
  }
}

extension on Iterable<String> {
  String? get firstOrNull => isEmpty ? null : first;
}
