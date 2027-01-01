import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/domain/proposal_entity.dart';
import '../../schemas/proposal_schemas.dart';
import '../ai_tool.dart';
import 'propose_tool.dart';

List<AiTool> trainingProposalTools(Ref ref, ProposalCreated? onCreated) => [
  proposeTool(
    ref,
    name: 'propose_exercises',
    title: 'Propose exercises',
    description: 'Propose new exercises for the library.',
    kind: ProposalKind.exercises,
    schema: ProposalSchemas.exercises,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_workout',
    title: 'Propose a workout',
    description:
        'Propose one workout (exercises with target sets, reps and weights). For a routine with several training '
        'days, call it once per workout. Reference existing exercises by exercise_id; unknown names become new '
        'exercises. There are no durations or rest times. When it is planned belongs in propose_workout_plan.',
    kind: ProposalKind.workout,
    schema: ProposalSchemas.workout,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_session_log',
    title: 'Propose logged workouts',
    description:
        'Propose one or more workouts or single exercises the user already did, with all sets. A single exercise (e.g. '
        'push-ups, a run or a bike ride) is a session with just that exercise and no name.',
    kind: ProposalKind.sessionLog,
    schema: ProposalSchemas.sessionLog,
    onCreated: onCreated,
  ),
];
