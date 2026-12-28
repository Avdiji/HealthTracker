import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../approvals/data/proposal_repo_impl.dart';
import '../../../../approvals/domain/proposal_entity.dart';
import '../../../../approvals/domain/proposal_usecases.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../ai_tool.dart';

/// Called after a proposal was created, e.g. to show a notification (F-AI-13).
typedef ProposalCreated = void Function(Proposal p);

/// Builds a `propose_*` tool: validate → pending proposal → "sent for approval". Never writes user data.
AiTool proposeTool(
  Ref ref, {
  required String name,
  required String title,
  required String description,
  required ProposalKind kind,
  required Map<String, dynamic> schema,
  ProposalCreated? onCreated,

  /// Turns the arguments into the proposal payload; by default they are the payload.
  Future<Map<String, dynamic>> Function(Map<String, dynamic> args)? prepare,
}) => AiTool(
  name: name,
  title: title,
  description:
      '$description Creates a proposal that the user reviews and approves in HealthTracker; nothing is saved before.',
  kind: ToolKind.proposal,
  inputSchema: schema,
  run: (args) async {
    final payload = Map<String, dynamic>.of(args);
    final sourceFile = payload.remove(AiTool.sourceFileArg) as String?;
    final p = await CreateProposalUseCase(ref.read(proposalRepoProvider))(
      kind: kind,
      payload: prepare == null ? payload : await prepare(payload),
      origin: name,
      sourceFile: sourceFile,
    );
    onCreated?.call(p);
    return {
      'status': 'pending_approval',
      'proposal_id': p.id,
      'title': p.title,
      'summary': p.summary,
      'message': 'Waiting for the user\'s approval; nothing is saved before.',
    };
  },
);
