import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/files/attachment_loader.dart';
import '../../../utils/exceptions/exception_mapper.dart';
import '../data/assistant_repo_impl.dart';
import '../data/tools/tool_registry.dart';
import '../domain/ai_client.dart';
import '../domain/ai_task_entity.dart';
import '../domain/ai_tools.dart';
import '../domain/assistant_config_entity.dart';
import '../domain/assistant_usecases.dart';
import '../domain/tool_call_log_entity.dart';
import 'assistant_provider.dart';

final class AskMessage {
  const AskMessage.user(this.text, {this.fileName}) : fromUser = true, proposalIds = const [];
  const AskMessage.ai(this.text, {this.proposalIds = const []}) : fromUser = false, fileName = null;

  final bool fromUser;
  final String text;
  final String? fileName;

  /// Proposals this answer created, shown as links to their review.
  final List<int> proposalIds;
}

final class AskState {
  const AskState({this.messages = const [], this.activity, this.error, this.failed});
  final List<AskMessage> messages;

  /// What is going on right now; null when idle.
  final String? activity;
  final String? error;

  /// The task to repeat with "Try again".
  final AiTask? failed;

  bool get busy => activity != null;
}

/// One conversation with the active AI (F-AI-08, F-AI-12). Lives as long as its screen; nothing of it is stored.
class AskAiNotifier extends Notifier<AskState> {
  AiConversation? _conversation;
  AssistantConfig? _cfg;

  @override
  AskState build() {
    ref.onDispose(() => _conversation?.cancel());
    return const AskState();
  }

  /// Sends [task]. Returns the ids of the proposals it led to.
  Future<List<int>> send(AiTask task) async {
    if (state.busy) return const [];
    final proposals = <int>[];
    state = AskState(
      messages: [
        ...state.messages,
        // A retry repeats the message that is already there.
        if (!identical(state.failed, task)) AskMessage.user(task.label, fileName: task.fileName),
      ],
      activity: 'Thinking …',
    );
    try {
      final tools = ref.read(toolRegistryProvider);
      final file = task.filePath == null
          ? null
          : await ref.read(attachmentLoaderProvider).load(task.filePath!, name: task.fileName);
      final conversation = _conversation ??= await _open(tools);
      if (!ref.mounted) {
        conversation.cancel();
        return const [];
      }
      final reply = await RunAssistantUseCase(conversation, tools)(
        file?.text == null
            ? task.instruction
            : '${task.instruction}\n\nContent of the file "${task.fileName ?? 'file'}":\n<file>\n${file!.text}\n</file>',
        attachments: [?file?.attachment],
        sourceFile: task.filePath,
        onTool: (t) => _activity(t.startsWith('propose_') ? 'Preparing a proposal …' : 'Reading your data …'),
        onProposal: proposals.add,
      );
      await _logUsage('${reply.inputTokens} tokens in, ${reply.outputTokens} out');
      if (!ref.mounted) return proposals;
      state = AskState(
        messages: [
          ...state.messages,
          AskMessage.ai(
            reply.text.isEmpty && proposals.isEmpty ? 'No answer. Try to ask differently.' : reply.text,
            proposalIds: proposals,
          ),
        ],
      );
    } catch (e) {
      final message = ExceptionMapper.message(e);
      if (!ref.mounted) return proposals;
      await _logUsage(message, ok: false);
      if (!ref.mounted) return proposals;
      state = AskState(
        messages: [
          ...state.messages,
          if (proposals.isNotEmpty) AskMessage.ai('', proposalIds: proposals),
        ],
        error: message,
        // Repeating it would propose the same things again.
        failed: proposals.isEmpty ? task : null,
      );
    }
    return proposals;
  }

  Future<AiConversation> _open(AiToolProvider tools) async {
    final (client, cfg) = await ref.read(getActiveClientProvider)();
    _cfg = cfg;
    return client.start(model: cfg.model!, system: tools.instructions, tools: await tools.listTools());
  }

  void _activity(String text) {
    if (ref.mounted) state = AskState(messages: state.messages, activity: text);
  }

  /// One line per request in the activity log, so the user can follow what it costs (F-AI-10).
  Future<void> _logUsage(String message, {bool ok = true}) async {
    if (_cfg == null || !ref.mounted) return;
    await ref
        .read(assistantRepoProvider)
        .addLog(
          ToolCallLog(
            at: DateTime.now(),
            tool: '${_cfg!.provider!.label} · ${_cfg!.model}',
            kind: ToolKind.system,
            ok: ok,
            message: message,
          ),
        );
  }
}

final askAiProvider = NotifierProvider.autoDispose<AskAiNotifier, AskState>(AskAiNotifier.new);
