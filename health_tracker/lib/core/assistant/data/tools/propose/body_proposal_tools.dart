import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/domain/proposal_entity.dart';
import '../../schemas/proposal_schemas.dart';
import '../mcp_tool.dart';
import 'propose_tool.dart';

List<McpTool> bodyProposalTools(Ref ref, ProposalCreated? onCreated) => [
  proposeTool(
    ref,
    name: 'propose_body_entry',
    title: 'Propose body entries',
    description: 'Propose body weight (kg) and measurements (cm) for one or more days.',
    kind: ProposalKind.bodyEntry,
    schema: ProposalSchemas.bodyEntry,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_intake_targets',
    title: 'Propose intake targets',
    description: 'Propose daily kcal, protein and (optionally) carbs targets with a short rationale.',
    kind: ProposalKind.intakeTargets,
    schema: ProposalSchemas.intakeTargets,
    onCreated: onCreated,
  ),
];
