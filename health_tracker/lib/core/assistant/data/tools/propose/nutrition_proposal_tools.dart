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
        'Propose food log entries for one meal, e.g. estimated from a photo. Give each item grams and macros per 100 g '
        '(or totals). Set food_id for items that match search_foods; others become new foods.',
    kind: ProposalKind.mealLog,
    schema: ProposalSchemas.mealLog,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_food',
    title: 'Propose a food',
    description: 'Propose a food with macros per 100 g, e.g. read from a nutrition label.',
    kind: ProposalKind.food,
    schema: ProposalSchemas.food,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_dish',
    title: 'Propose a dish',
    description: 'Propose a dish (recipe) made of ingredients in grams, with the number of servings.',
    kind: ProposalKind.dish,
    schema: ProposalSchemas.dish,
    onCreated: onCreated,
  ),
];
