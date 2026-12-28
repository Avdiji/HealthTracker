import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/exceptions/app_exception.dart';
import '../../../../approvals/data/record_store_impl.dart';
import '../../../../approvals/domain/proposal_entity.dart';
import '../../../../approvals/domain/record_change_usecases.dart';
import '../../../../approvals/domain/record_type.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../assistant_repo_impl.dart';
import '../../schemas/proposal_schemas.dart';
import '../ai_tool.dart';
import 'propose_tool.dart';

/// Edits and deletions of existing records. Like every proposal, applied only after the user approved them.
List<AiTool> changeProposalTools(Ref ref, ProposalCreated? onCreated) {
  /// Only records from categories the user shares can be touched (F-AI-09).
  Future<void> checkShared(RecordType t) async {
    final category = switch (t) {
      RecordType.foodEntry || RecordType.activity => DataCategory.nutrition,
      RecordType.exercise || RecordType.workout || RecordType.session => DataCategory.training,
      RecordType.bodyEntry => DataCategory.body,
    };
    if (!(await ref.read(assistantRepoProvider).getPolicy()).allows(category)) {
      throw ValidationException('Not shared: the user does not share "${category.label}" with you.');
    }
  }

  BuildRecordChangeUseCase build() => BuildRecordChangeUseCase(ref.read(recordStoreProvider), checkShared);

  return [
    proposeTool(
      ref,
      name: 'propose_edit',
      title: 'Propose edits',
      description:
          'Propose changes to existing records: food entries, activities, exercises, workouts, logged workouts '
          '(session) and body entries. Read the record first and use its id. Put changes that belong together in one call.',
      kind: ProposalKind.edit,
      schema: ProposalSchemas.edit,
      onCreated: onCreated,
      prepare: (a) => build().edit(a),
    ),
    proposeTool(
      ref,
      name: 'propose_delete',
      title: 'Propose deletions',
      description:
          'Propose deleting existing records by id. Only when the user asked for it. Deleting an exercise also deletes '
          'every set ever logged for it; prefer editing when that is enough.',
      kind: ProposalKind.delete,
      schema: ProposalSchemas.delete,
      onCreated: onCreated,
      prepare: (a) => build().delete(a),
    ),
  ];
}
