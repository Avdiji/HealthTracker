import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../sessions/domain/session_entity.dart';
import 'proposal_payloads.dart';
import 'record_store.dart';
import 'record_type.dart';

/// Turns the arguments of `propose_edit` / `propose_delete` into a payload the user can judge: the app itself looks up
/// the current record, so what the review shows never depends on what the model claims.
///
/// Payload: `{items: [{include, type, id, label, detail, effect, before, set?}], rationale?}`
final class BuildRecordChangeUseCase {
  const BuildRecordChangeUseCase(this._store, this._checkShared);
  final RecordStore _store;

  /// Throws when the user doesn't share this kind of record.
  final Future<void> Function(RecordType type) _checkShared;

  Future<Map<String, dynamic>> edit(Map<String, dynamic> args) async => {
    ...await _build(args['changes'], 'changes', isDelete: false),
    'rationale': ?args['rationale'],
  };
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
        ..removeWhere(
          (k, v) =>
              _same(before[k], v) || (type == RecordType.workout && k == 'exercises' && _sameTargets(before[k], v)),
        );
      if (set.isEmpty) throw ValidationException('$where: nothing would change.');
      await _store.check(type, id, set);
      items.add({...item, 'effect': '', 'set': set});
    }
    return {'items': items};
  }

  /// The same exercises in the same order with the same targets. The other fields of an exercise are not part of a
  /// workout and can't be changed through it.
  static bool _sameTargets(Object? a, Object? b) {
    if (a is! List || b is! List || a.length != b.length) return false;
    for (final (i, x) in a.indexed) {
      final y = b[i];
      if (x is! Map || y is! Map) return false;
      final sameExercise = y['exercise_id'] != null
          ? x['exercise_id'] == y['exercise_id']
          : '${x['name']}'.toLowerCase() == '${y['name']}'.toLowerCase();
      if (!sameExercise) return false;
      for (final k in const ['sets', 'reps', 'weight_kg', 'duration_sec', 'distance']) {
        if (x[k] != y[k]) return false;
      }
    }
    return true;
  }

  /// A missing text or list counts as empty.
  static bool _same(Object? a, Object? b) {
    if (a is List || b is List) return '${a ?? const []}' == '${b ?? const []}';
    return a == b || ((a == null || a == '') && (b == null || b == ''));
  }

  static String _label(RecordType t, Map<String, dynamic> r) => switch (t) {
    RecordType.bodyEntry => 'Body · ${r['date']}',
    RecordType.session => Session.nameOf(r),
    _ => r['name'] as String,
  };

  static String _detail(RecordType t, Map<String, dynamic> r) => switch (t) {
    RecordType.foodEntry => '${r['day']} · ${r['meal']} · ${(r['kcal'] as num).round()} kcal',
    RecordType.exercise => 'Exercise',
    RecordType.workout => 'Workout · ${(r['exercises'] as List).length} exercises',
    RecordType.session => '${(r['started_at'] as String).substring(0, 10)} · ${r['sets']} sets',
    RecordType.bodyEntry => [
      if (r['weight_kg'] != null) '${(r['weight_kg'] as num).plain} kg',
      for (final k in const ['waist', 'chest', 'arm', 'hips'])
        if (r['${k}_cm'] != null) '$k ${(r['${k}_cm'] as num).plain} cm',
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
