import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/num_ext.dart';
import 'proposal_payloads.dart';
import 'record_store.dart';
import 'record_type.dart';

/// Turns the arguments of `propose_edit` / `propose_delete` into a payload the user can judge: the app itself looks up
/// the current record, so what the review shows never depends on what the model claims.
///
/// Payload: `{items: [{include, type, id, label, detail, effect, before, set?}]}`
final class BuildRecordChangeUseCase {
  const BuildRecordChangeUseCase(this._store, this._checkShared);
  final RecordStore _store;

  /// Throws when the user doesn't share this kind of record.
  final Future<void> Function(RecordType type) _checkShared;

  Future<Map<String, dynamic>> edit(Map<String, dynamic> args) => _build(args['changes'], 'changes', isDelete: false);
  Future<Map<String, dynamic>> delete(Map<String, dynamic> args) => _build(args['items'], 'items', isDelete: true);

  Future<Map<String, dynamic>> _build(Object? raw, String key, {required bool isDelete}) async {
    if (raw is! List || raw.isEmpty) throw ValidationException('"$key" must be a list with at least one record.');
    final items = <Map<String, dynamic>>[];
    final seen = <(RecordType, int)>{};
    for (final (i, e) in raw.indexed) {
      final where = '$key[$i]';
      if (e is! Map) throw ValidationException('$where must be an object.');
      final (type, id) = ProposalPayloads.recordRef(e.cast<String, dynamic>(), where);
      if (!seen.add((type, id))) throw ValidationException('$where: ${type.id} $id is listed twice.');
      await _checkShared(type);
      final before = await _store.snapshot(type, id, forDelete: isDelete);
      if (before == null) throw NotFoundException('$where: there is no ${type.id} with id $id. Use the read tools.');
      final item = {
        'include': true,
        'type': type.id,
        'id': id,
        'label': _label(type, before),
        'detail': _detail(type, before),
        'before': before,
      };
      if (isDelete) {
        items.add({...item, 'effect': _effect(type, before)});
        continue;
      }
      final set = ProposalPayloads.recordFields(type, e['set'], '$where.set')
        ..removeWhere((k, v) => _same(before[k], v));
      if (set.isEmpty) throw ValidationException('$where: nothing would change.');
      await _store.check(type, id, set);
      items.add({...item, 'effect': '', 'set': set});
    }
    return {'items': items};
  }

  /// A missing text or list counts as empty.
  static bool _same(Object? a, Object? b) {
    if (a is List || b is List) return '${a ?? const []}' == '${b ?? const []}';
    return a == b || ((a == null || a == '') && (b == null || b == ''));
  }

  static String _label(RecordType t, Map<String, dynamic> r) =>
      t == RecordType.bodyEntry ? 'Body · ${r['date']}' : r['name'] as String;

  static String _detail(RecordType t, Map<String, dynamic> r) => switch (t) {
    RecordType.foodEntry => '${r['day']} · ${r['meal']} · ${(r['kcal'] as num).round()} kcal',
    RecordType.activity => '${r['day']} · ${(r['kcal'] as num).round()} kcal',
    RecordType.exercise => 'Exercise',
    RecordType.workout => 'Workout · ${(r['exercises'] as List).length} exercises',
    RecordType.session => '${(r['started_at'] as String).substring(0, 10)} · ${r['sets']} sets',
    RecordType.bodyEntry => [
      if (r['weight_kg'] != null) '${(r['weight_kg'] as num).trim} kg',
      for (final k in const ['waist', 'chest', 'arm', 'hips'])
        if (r['${k}_cm'] != null) '$k ${(r['${k}_cm'] as num).trim} cm',
    ].join(' · '),
  };

  /// What goes along with a deletion.
  static String _effect(RecordType t, Map<String, dynamic> r) {
    if (t != RecordType.exercise) return '';
    final sets = r['logged_sets'] as int, sessions = r['logged_in'] as int, workouts = r['used_in'] as int;
    return [
      if (sets > 0)
        'Also deletes $sets logged set${sets == 1 ? '' : 's'} from $sessions workout${sessions == 1 ? '' : 's'} in your history.',
      if (workouts > 0) 'It is taken out of $workouts saved workout${workouts == 1 ? '' : 's'}.',
    ].join(' ');
  }
}

/// One changed field, ready to show: "kcal", "350", "420".
typedef FieldChange = ({String label, String before, String after});

/// The field changes of one edit item.
List<FieldChange> describeChanges(Map<String, dynamic> item) {
  final before = item['before'] as Map, set = item['set'] as Map? ?? const {};
  return [
    for (final e in set.entries)
      (label: _fieldLabels[e.key] ?? '${e.key}', before: _show(e.key, before[e.key]), after: _show(e.key, e.value)),
  ];
}

const _fieldLabels = {
  'day': 'Day',
  'time': 'Time',
  'meal': 'Meal',
  'name': 'Name',
  'grams': 'Amount (g)',
  'kcal': 'Energy (kcal)',
  'protein_g': 'Protein (g)',
  'carbs_g': 'Carbs (g)',
  'fat_g': 'Fat (g)',
  'note': 'Note',
  'notes': 'Notes',
  'muscle_groups': 'Muscles',
  'equipment': 'Equipment',
  'category': 'Category',
  'exercises': 'Exercises',
  'started_at': 'Start',
  'kcal_burned': 'Burned (kcal)',
  'weight_kg': 'Weight (kg)',
  'waist_cm': 'Waist (cm)',
  'chest_cm': 'Chest (cm)',
  'arm_cm': 'Arm (cm)',
  'hips_cm': 'Hips (cm)',
};

String _show(Object? key, Object? v) => switch (v) {
  null || '' => '–',
  final num n => n.trim,
  final List<Object?> l when l.isEmpty => '–',
  final List<Object?> l when key == 'exercises' => l.map((e) => _exercise(e! as Map)).join('\n'),
  final List<Object?> l => l.join(', '),
  final String s when key == 'started_at' && s.length >= 16 => s.substring(0, 16).replaceFirst('T', ' '),
  _ => '$v',
};

/// "Squat 3 × 5 · 100 kg" for a workout, "Squat 100×5, 105×5" for a logged one.
String _exercise(Map<Object?, Object?> e) {
  final sets = e['sets'];
  if (sets is List) return '${e['name']} ${sets.map((s) => _set(s as Map)).join(', ')}';
  final amount =
      e['reps'] ?? (e['duration_sec'] != null ? '${e['duration_sec']} s' : null) ?? _km(e['distance']) ?? '–';
  final weight = e['weight_kg'] as num?;
  return '${e['name']} $sets × $amount${weight == null ? '' : ' · ${weight.trim} kg'}';
}

String _set(Map<Object?, Object?> s) {
  final weight = s['weight_kg'] as num?, reps = s['reps'];
  if (weight != null) return '${weight.trim}×${reps ?? 0}';
  if (reps != null) return '$reps';
  return s['duration_sec'] != null ? '${s['duration_sec']} s' : _km(s['distance']) ?? '–';
}

String? _km(Object? v) => v is num ? '${v.trim} km' : null;
