import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/data/proposal_repo_impl.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../mcp_tool.dart';

List<McpTool> proposalReadTools(Ref ref) => [
  McpTool(
    name: 'list_pending_proposals',
    title: 'List pending proposals',
    description: 'Proposals still waiting for the user\'s approval. Check before proposing to avoid duplicates.',
    kind: ToolKind.read,
    run: (_) async => {'pending': (await ref.read(proposalRepoProvider).getPending()).map((p) => p.toJson()).toList()},
  ),
];
