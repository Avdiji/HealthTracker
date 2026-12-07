import '../../../utils/exceptions/app_exception.dart';
import 'plan_entity.dart';
import 'plan_repo.dart';

final class SavePlanUseCase {
  const SavePlanUseCase(this._repo);
  final PlanRepo _repo;

  Future<int> call(Plan plan) async {
    if (plan.name.trim().isEmpty) throw const ValidationException('A plan needs a name.');
    if (plan.weeks < 1) throw const ValidationException('A plan lasts at least one week.');
    final id = await _repo.save(plan.copyWith(name: plan.name.trim()));
    if (plan.isActive) await _repo.setActive(id);
    return id;
  }
}

/// Only one plan can be active at a time.
final class SetActivePlanUseCase {
  const SetActivePlanUseCase(this._repo);
  final PlanRepo _repo;

  Future<void> call(int? id) => _repo.setActive(id);
}

final class DeletePlanUseCase {
  const DeletePlanUseCase(this._repo);
  final PlanRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}
