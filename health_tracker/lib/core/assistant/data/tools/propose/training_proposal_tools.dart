import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/domain/proposal_entity.dart';
import '../../schemas/proposal_schemas.dart';
import '../mcp_tool.dart';
import 'propose_tool.dart';

List<McpTool> trainingProposalTools(Ref ref, ProposalCreated? onCreated) => [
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
    title: 'Propose a workout template',
    description: 'Propose a workout template. Reference existing exercises by exercise_id; unknown names become new exercises.',
    kind: ProposalKind.workout,
    schema: ProposalSchemas.workoutTool,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_plan',
    title: 'Propose a fitness plan',
    description:
        'Propose a weekly plan: new templates in "workouts", and "days" that map weekdays to a workout name or an existing workout_id.',
    kind: ProposalKind.plan,
    schema: ProposalSchemas.plan,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_session_log',
    title: 'Propose logged workouts',
    description: 'Propose one or more already tracked workouts (e.g. from an imported file), with all sets.',
    kind: ProposalKind.sessionLog,
    schema: ProposalSchemas.sessionLog,
    onCreated: onCreated,
  ),
];
