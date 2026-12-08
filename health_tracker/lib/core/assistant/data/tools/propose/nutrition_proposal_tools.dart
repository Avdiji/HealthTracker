import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/domain/proposal_entity.dart';
import '../../schemas/proposal_schemas.dart';
import '../mcp_tool.dart';
import 'propose_tool.dart';

List<McpTool> nutritionProposalTools(Ref ref, ProposalCreated? onCreated) => [
  proposeTool(
    ref,
    name: 'propose_meal_log',
    title: 'Propose a meal',
    description:
        'Propose what the user ate at one meal, e.g. estimated from a photo. Give one element per dish or drink, '
        'with estimated totals (kcal and macros) for the whole portion; put the ingredients you see in "ingredients" '
        'as plain text. Every dish becomes its own food log entry. The app keeps no food or recipe library for you, '
        'so never split a dish into ingredient entries.',
    kind: ProposalKind.mealLog,
    schema: ProposalSchemas.mealLog,
    onCreated: onCreated,
  ),
];
