import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/exceptions/app_exception.dart';
import '../../../../approvals/data/proposal_repo_impl.dart';
import '../../../../approvals/domain/plan_proposal_usecases.dart';
import '../../../../approvals/domain/proposal_entity.dart';
import '../../../../schedule/data/schedule_repo_impl.dart';
import '../../../../workouts/data/workout_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../assistant_repo_impl.dart';
import '../../schemas/proposal_schemas.dart';
import '../ai_tool.dart';
import 'propose_tool.dart';

/// When workouts are planned (F-WO-13). Applied only after the user approved it.
List<AiTool> planProposalTools(Ref ref, ProposalCreated? onCreated) => [
  proposeTool(
    ref,
    name: 'propose_workout_plan',
    title: 'Propose when to train',
    description:
        'Propose when workouts are planned: on weekdays, every N days, or in the one repeating order of workouts and '
        'rest days (one entry per day). Also changes and removes plans (type "none"). Read list_workouts first. A workout '
        'has one plan at most: being in the order replaces its own one. "order" replaces the whole order. For workouts '
        'you have just proposed, use their name; the user approves those first.',
    kind: ProposalKind.workoutPlan,
    schema: ProposalSchemas.workoutPlan,
    onCreated: onCreated,
    prepare: (a) async {
      if (!(await ref.read(assistantRepoProvider).getPolicy()).allows(DataCategory.training)) {
        throw ValidationException('Not shared: the user does not share "${DataCategory.training.label}" with you.');
      }
      return BuildPlanProposalUseCase(
        ref.read(scheduleRepoProvider),
        ref.read(workoutRepoProvider),
        ref.read(proposalRepoProvider),
      )(a);
    },
  ),
];
