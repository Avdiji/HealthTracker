import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/data/proposal_repo_impl.dart';
import '../../../../approvals/domain/proposal_entity.dart';
import '../../../../approvals/domain/proposal_usecases.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../../assistant_repo_impl.dart';
import '../mcp_tool.dart';

/// Called after a proposal was created, e.g. to show a notification (F-AI-13).
typedef ProposalCreated = void Function(Proposal p);

/// Builds a `propose_*` tool: validate → pending proposal → "sent for approval". Never writes user data.
McpTool proposeTool(
  Ref ref, {
  required String name,
  required String title,
  required String description,
  required ProposalKind kind,
  required Map<String, dynamic> schema,
  ProposalCreated? onCreated,
}) => McpTool(
  name: name,
  title: title,
  description:
      '$description Creates a proposal that the user reviews and approves in HealthTracker; nothing is saved before.',
  kind: ToolKind.proposal,
  inputSchema: schema,
  run: (args) async {
    final handoffId = Args.str(args, 'handoff_id');
    final payload = Map<String, dynamic>.of(args)..remove('handoff_id');
    final handoff = handoffId == null ? null : await ref.read(assistantRepoProvider).handoff(handoffId);
    final p = await CreateProposalUseCase(ref.read(proposalRepoProvider))(
      kind: kind,
      payload: payload,
      origin: name,
      handoffId: handoffId,
      sourceFile: handoff?.filePath,
    );
    onCreated?.call(p);
    return {
      'status': 'pending_approval',
      'proposal_id': p.id,
      'title': p.title,
      'summary': p.summary,
      'message': 'Sent to HealthTracker for approval. The user reviews it in the app; nothing is saved before.',
    };
  },
);
