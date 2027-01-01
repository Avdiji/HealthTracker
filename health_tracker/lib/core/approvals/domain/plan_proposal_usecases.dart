import 'dart:convert';

import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../schedule/domain/plan_json.dart';
import '../../schedule/domain/schedule_entity.dart';
import '../../schedule/domain/schedule_repo.dart';
import '../../schedule/domain/schedule_usecases.dart';
import '../../schedule/domain/workout_plan_entity.dart';
import '../../workouts/domain/workout_repo.dart';
import 'proposal_entity.dart';
import 'proposal_payloads.dart';
import 'proposal_repo.dart';

/// The plan an item of a plan proposal replaces, as the app knows it.
Map<String, dynamic>? _planNow(Schedule s, Map<String, dynamic> item) {
  if (item['type'] == 'order') return s.order?.toJson();
  final id = item['workout_id'] as int?;
  return id == null ? null : s.planOf(id, Days.today)?.toJson();
}

/// Turns the arguments of `propose_workout_plan` into a payload the user can judge: the app itself looks up the workouts
/// and the plans they have now.
final class BuildPlanProposalUseCase {
  const BuildPlanProposalUseCase(this._schedule, this._workouts, this._proposals);
  final ScheduleRepo _schedule;
  final WorkoutRepo _workouts;
  final ProposalRepo _proposals;

  Future<Map<String, dynamic>> call(Map<String, dynamic> args) async {
    final items = ProposalPayloads.included(ProposalPayloads.normalize(ProposalKind.workoutPlan, args)['plans']);
    final all = await _workouts.getAll();
    final schedule = await _schedule.get();
    final waiting = {
      for (final p in await _proposals.getPending())
        if (p.kind == ProposalKind.workout) (p.payload['name'] as String).toLowerCase(): p.payload['name'] as String,
    };

    /// The id and name of a workout; one that still waits for approval has no id yet.
    Map<String, dynamic> find(Map<String, dynamic> ref) {
      final id = ref['workout_id'] as int?, name = ref['name'] as String;
      final w = all.where((w) => id != null ? w.id == id : w.name.toLowerCase() == name.toLowerCase()).firstOrNull;
      if (w != null) return {'workout_id': w.id, 'name': w.name};
      final proposed = id == null ? waiting[name.toLowerCase()] : null;
      if (proposed != null) return {'workout_id': null, 'name': proposed};
      throw NotFoundException(
        'There is no workout ${id == null ? 'called "$name"' : 'with id $id'}. Use list_workouts, or propose_workout first.',
      );
    }

    final out = <Map<String, dynamic>>[];
    final seen = <Object?>{};
    for (final i in items) {
      final isOrder = i['type'] == 'order';
      final item = {
        ...i,
        if (!isOrder) ...find(i),
        if (isOrder)
          'order': [for (final s in (i['order'] as List).cast<Map<String, dynamic>>()) s['rest'] == true ? s : find(s)],
      };
      if (!seen.add(isOrder ? 'order' : (item['name'] as String).toLowerCase())) {
        throw ValidationException('${isOrder ? 'The order' : item['name']} is listed twice.');
      }
      final before = _planNow(schedule, item);
      // The same order again may still have another start.
      if (!isOrder && jsonEncode(before ?? {'type': 'none'}) == jsonEncode(_comparable(item))) {
        throw ValidationException('${isOrder ? 'The order' : item['name']}: nothing would change.');
      }
      out.add({
        ...item,
        'before': before,
        'replaces': [
          if (isOrder)
            for (final id in {for (final s in item['order'] as List) (s as Map)['workout_id']})
              if (schedule.plans.containsKey(id)) schedule.names[id],
        ],
      });
    }
    return {'plans': out};
  }

  static Map<String, dynamic> _comparable(Map<String, dynamic> item) =>
      planFromPayload(item)?.toJson() ?? {'type': 'none'};
}

/// Saves the plans of an approved proposal. Only called by the committer, inside its transaction.
final class ApplyPlanProposalUseCase {
  const ApplyPlanProposalUseCase(this._schedule, this._workouts);
  final ScheduleRepo _schedule;
  final WorkoutRepo _workouts;

  /// [label] names an item for the user.
  Future<int> call(Map<String, dynamic> payload, {required String Function(Map<String, dynamic> item) label}) async {
    final items = ProposalPayloads.included(payload['plans']);
    if (items.isEmpty) {
      throw const ValidationException('Nothing selected.', code: ErrorCode.nothingSelected);
    }
    final now = await _schedule.get();
    for (final i in items) {
      // A file import has nothing to compare with.
      if (i.containsKey('before') && jsonEncode(_planNow(now, i)) != jsonEncode(i['before'])) {
        throw ValidationException(
          'The plan of ${i['name']} has changed since this was proposed.',
          code: ErrorCode.recordChanged,
          args: [label(i)],
        );
      }
    }
    Future<int> idOf(int? id, String name) async {
      final w = id == null ? await _workouts.byName(name) : await _workouts.byId(id);
      if (w != null) return w.id!;
      throw NotFoundException('There is no workout called "$name".', code: ErrorCode.planWorkoutUnknown, args: [name]);
    }

    final save = SavePlanUseCase(_schedule);
    // The order goes last: its workouts lose their own plan.
    for (final i in items.where((i) => i['type'] != 'order')) {
      await save(await idOf(i['workout_id'] as int?, i['name'] as String), planFromPayload(i));
    }
    for (final i in items.where((i) => i['type'] == 'order')) {
      final o = planFromPayload(i)! as WorkoutOrder;
      checkPlan(o);
      final today = Days.today;
      await _schedule.saveOrder(
        o.copyWith(
          nextDay: o.nextDay.isBefore(today) ? today : null,
          slots: [
            for (final s in o.slots) s.isRest ? s : OrderSlot(workoutId: await idOf(s.workoutId, s.name), name: s.name),
          ],
        ),
      );
    }
    return items.length;
  }
}
