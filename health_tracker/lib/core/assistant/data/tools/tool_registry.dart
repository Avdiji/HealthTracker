import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/android/notification_service.dart';
import '../../../../services/mcp/models/json_rpc.dart';
import '../../../../utils/exceptions/app_exception.dart';
import '../../../../utils/exceptions/exception_mapper.dart';
import '../../domain/assistant_repo.dart';
import '../../domain/tool_call_log_entity.dart';
import '../assistant_repo_impl.dart';
import 'mcp_tool.dart';
import 'propose/body_proposal_tools.dart';
import 'propose/nutrition_proposal_tools.dart';
import 'propose/propose_tool.dart';
import 'propose/training_proposal_tools.dart';
import 'read/body_tools.dart';
import 'read/nutrition_tools.dart';
import 'read/profile_tools.dart';
import 'read/progress_tools.dart';
import 'read/proposal_read_tools.dart';
import 'read/training_tools.dart';
import 'system_tools.dart';

/// All MCP tools, filtered by the user's data access policy (F-AI-09). Logs every call (F-AI-10).
final class ToolRegistry implements McpToolProvider {
  ToolRegistry(Ref ref, this._repo, {ProposalCreated? onProposal})
    : _tools = {
        for (final t in [
          ...systemTools(ref),
          ...profileTools(ref),
          ...trainingTools(ref),
          ...progressTools(ref),
          ...nutritionTools(ref),
          ...bodyTools(ref),
          ...proposalReadTools(ref),
          ...trainingProposalTools(ref, onProposal),
          ...nutritionProposalTools(ref, onProposal),
          ...bodyProposalTools(ref, onProposal),
        ])
          t.name: t,
      };

  final AssistantRepo _repo;
  final Map<String, McpTool> _tools;

  Iterable<McpTool> get all => _tools.values;

  @override
  String get instructions => serverInstructions;

  @override
  Future<List<Map<String, dynamic>>> listTools() async {
    final policy = await _repo.getPolicy();
    return [
      for (final t in _tools.values)
        if (t.kind != ToolKind.proposal || policy.proposalsEnabled) t.describe(),
    ];
  }

  @override
  Future<McpToolResult> callTool(String name, Map<String, dynamic> args) async {
    final tool = _tools[name];
    if (tool == null) return _log(name, ToolKind.read, McpToolResult('Unknown tool "$name".', isError: true));
    final policy = await _repo.getPolicy();
    if (tool.kind == ToolKind.proposal && !policy.proposalsEnabled) {
      return _log(
        name,
        tool.kind,
        const McpToolResult('The user turned off proposals in HealthTracker.', isError: true),
      );
    }
    if (tool.category != null && !policy.allows(tool.category!)) {
      return _log(
        name,
        tool.kind,
        McpToolResult('Not shared: the user does not share "${tool.category!.label}" with Claude.', isError: true),
      );
    }
    try {
      final result = await tool.run(args);
      final text = jsonEncode(result);
      return await _log(
        name,
        tool.kind,
        McpToolResult(text, structured: result is Map<String, dynamic> ? result : null),
      );
    } on AppException catch (e) {
      return await _log(name, tool.kind, McpToolResult(e.message, isError: true));
    } catch (e) {
      return await _log(name, tool.kind, McpToolResult(ExceptionMapper.message(e), isError: true));
    }
  }

  Future<McpToolResult> _log(String tool, ToolKind kind, McpToolResult r) async {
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
    onProposal: (p) =>
        ref.read(notificationServiceProvider).showProposal(id: p.id!, title: p.title, summary: p.summary),
  ),
);
