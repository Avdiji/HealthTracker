import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../l10n/proposal_text.dart';
import '../../../../services/android/notification_service.dart';
import '../../../../utils/exceptions/app_exception.dart';
import '../../domain/ai_tools.dart';
import '../../domain/assistant_repo.dart';
import '../../domain/tool_call_log_entity.dart';
import '../assistant_repo_impl.dart';
import 'ai_tool.dart';
import 'propose/body_proposal_tools.dart';
import 'propose/change_proposal_tools.dart';
import 'propose/nutrition_proposal_tools.dart';
import 'propose/plan_proposal_tools.dart';
import 'propose/propose_tool.dart';
import 'propose/training_proposal_tools.dart';
import 'read/body_tools.dart';
import 'read/nutrition_tools.dart';
import 'read/profile_tools.dart';
import 'read/progress_tools.dart';
import 'read/proposal_read_tools.dart';
import 'read/training_tools.dart';
import 'system_tools.dart';

/// All tools, filtered by the user's data access policy (F-AI-09). Logs every call (F-AI-10).
final class ToolRegistry implements AiToolProvider {
  ToolRegistry(Ref ref, this._repo, {ProposalCreated? onProposal})
    : _tools = {
        for (final t in [
          ...profileTools(ref),
          ...trainingTools(ref),
          ...progressTools(ref),
          ...nutritionTools(ref),
          ...bodyTools(ref),
          ...proposalReadTools(ref),
          ...trainingProposalTools(ref, onProposal),
          ...planProposalTools(ref, onProposal),
          ...nutritionProposalTools(ref, onProposal),
          ...bodyProposalTools(ref, onProposal),
          ...changeProposalTools(ref, onProposal),
        ])
          t.name: t,
      };

  final AssistantRepo _repo;
  final Map<String, AiTool> _tools;

  Iterable<AiTool> get all => _tools.values;

  @override
  String get instructions => assistantInstructions(DateTime.now(), language: L10n.language);

  @override
  Future<List<AiToolSpec>> listTools() async {
    final policy = await _repo.getPolicy();
    return [
      for (final t in _tools.values)
        if (t.kind != ToolKind.proposal || policy.proposalsEnabled) t.spec,
    ];
  }

  @override
  Future<AiToolResult> callTool(String name, Map<String, dynamic> args, {String? sourceFile}) async {
    final tool = _tools[name];
    if (tool == null) return _log(name, ToolKind.read, AiToolResult('Unknown tool "$name".', isError: true));
    final policy = await _repo.getPolicy();
    if (tool.kind == ToolKind.proposal && !policy.proposalsEnabled) {
      return _log(
        name,
        tool.kind,
        const AiToolResult('The user turned off proposals in HealthTracker.', isError: true),
      );
    }
    if (tool.category != null && !policy.allows(tool.category!)) {
      return _log(
        name,
        tool.kind,
        AiToolResult('Not shared: the user does not share "${tool.category!.label}" with you.', isError: true),
      );
    }
    try {
      final result = await tool.run({
        for (final e in args.entries)
          if (e.key != AiTool.sourceFileArg) e.key: e.value,
        if (tool.kind == ToolKind.proposal) AiTool.sourceFileArg: ?sourceFile,
      });
      final text = jsonEncode(result);
      return await _log(
        name,
        tool.kind,
        AiToolResult(text, proposalId: result is Map ? result['proposal_id'] as int? : null),
      );
    } on AppException catch (e) {
      return await _log(name, tool.kind, AiToolResult(e.message, isError: true));
    } catch (e) {
      return await _log(name, tool.kind, AiToolResult('Something went wrong: $e', isError: true));
    }
  }

  Future<AiToolResult> _log(String tool, ToolKind kind, AiToolResult r) async {
    try {
      await _repo.addLog(
        ToolCallLog(
          at: DateTime.now(),
          tool: tool,
          kind: kind,
          ok: !r.isError,
          bytes: utf8.encode(r.text).length,
          message: r.isError ? r.text : '',
        ),
      );
    } catch (_) {}
    return r;
  }
}

final toolRegistryProvider = Provider<ToolRegistry>(
  (ref) => ToolRegistry(
    ref,
    ref.watch(assistantRepoProvider),
    onProposal: (p) async {
      // In the app the answer links to the proposal; a notification is for when the user left meanwhile. It is only
      // a bonus: the proposal is stored already, so a failure here must not look like a failed proposal to the AI.
      try {
        if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) return;
        await ref
            .read(notificationServiceProvider)
            .showProposal(id: p.id!, title: p.displayTitle, summary: p.displaySummary);
      } catch (_) {}
    },
  ),
);
