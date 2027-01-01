import '../../../utils/exceptions/app_exception.dart';
import 'ai_client.dart';
import 'ai_provider_entity.dart';
import 'ai_tools.dart';
import 'assistant_config_entity.dart';
import 'assistant_repo.dart';
import 'tool_call_log_entity.dart';

/// "192.168.1.20:11434/" → "http://192.168.1.20:11434". Hosts without a scheme are home servers, so http.
String normalizeServerUrl(String input) {
  var u = input.trim();
  if (u.isEmpty) {
    throw const ValidationException('Enter the address of your Ollama server.', code: ErrorCode.serverUrlMissing);
  }
  if (!u.contains('://')) u = u.startsWith('ollama.com') ? 'https://$u' : 'http://$u';
  u = u.replaceFirst(RegExp(r'/+(api/?|v1/?)?$'), '');
  final uri = Uri.tryParse(u);
  if (uri == null || uri.host.isEmpty || !{'http', 'https'}.contains(uri.scheme)) {
    throw const ValidationException('That does not look like a server address.', code: ErrorCode.serverUrlInvalid);
  }
  return u;
}

/// Tries the key with one tiny request, then stores it and makes the provider the active one (F-AI-06).
/// Nothing is stored when the test fails.
final class ConnectProviderUseCase {
  const ConnectProviderUseCase(this._repo, this._clients);
  final AssistantRepo _repo;
  final AiClientFactory _clients;

  /// Without a new [apiKey] the stored one is kept. Returns the model in use.
  Future<String> call(AiProvider provider, {String? apiKey, String? serverUrl}) async {
    final typed = apiKey?.trim() ?? '';
    final key = typed.isNotEmpty ? typed : await _repo.apiKey(provider);
    if (provider.needsKey && (key == null || key.isEmpty)) {
      throw ValidationException('No ${provider.label} API key.', code: ErrorCode.keyMissing, args: [provider.label]);
    }
    // Anything else can't be sent as a header, and the error would show the key.
    if (key != null && !RegExp(r'^[!-~]*$').hasMatch(key)) {
      throw const ValidationException('That does not look like an API key.', code: ErrorCode.keyInvalid);
    }
    final url = provider.hasServerUrl ? normalizeServerUrl(serverUrl ?? '') : null;
    final cfg = await _repo.getConfig();
    final client = _clients.create(provider, AiCredentials(apiKey: key, serverUrl: url));
    // A stored model only counts for the same server.
    final kept = url == null || url == cfg.ollamaUrl ? cfg.models[provider] : null;
    final model = kept ?? await client.suggestModel();
    // With a tool, so a model that can't use tools fails here and not on the first meal.
    await client
        .start(
          model: model,
          system: 'Connection test. Reply with OK.',
          tools: const [
            AiToolSpec(
              name: 'ping',
              description: 'Does nothing.',
              schema: {'type': 'object', 'properties': <String, Object>{}},
            ),
          ],
        )
        .send('Reply with OK.');
    if (typed.isNotEmpty) await _repo.saveApiKey(provider, typed);
    await _repo.saveConfig(cfg.withModel(provider, model, ollamaUrl: url).activate(provider));
    return model;
  }
}

/// Switches to a provider that is already set up, or turns AI off with null.
final class ActivateProviderUseCase {
  const ActivateProviderUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call(AiProvider? p) async {
    final cfg = await _repo.getConfig();
    if (p != null && !cfg.isSetUp(p)) {
      throw ValidationException('${p.label} is not set up yet.', code: ErrorCode.providerNotSetUp, args: [p.label]);
    }
    await _repo.saveConfig(cfg.activate(p));
  }
}

final class SetModelUseCase {
  const SetModelUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call(AiProvider p, String model) async =>
      _repo.saveConfig((await _repo.getConfig()).withModel(p, model));
}

/// Deletes the key and settings of a provider.
final class ForgetProviderUseCase {
  const ForgetProviderUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call(AiProvider p) async {
    await _repo.saveApiKey(p, null);
    await _repo.saveConfig((await _repo.getConfig()).without(p));
  }
}

/// The client of the active provider, together with its model.
final class GetActiveClientUseCase {
  const GetActiveClientUseCase(this._repo, this._clients);
  final AssistantRepo _repo;
  final AiClientFactory _clients;

  Future<(AiClient, AssistantConfig)> call() async {
    final cfg = await _repo.getConfig();
    if (!cfg.isReady) throw const ValidationException('No AI is set up.', code: ErrorCode.noAi);
    final p = cfg.provider!;
    final key = await _repo.apiKey(p);
    if (p.needsKey && key == null) {
      throw AuthException('The ${p.label} API key is missing.', code: ErrorCode.keyLost, args: [p.label]);
    }
    return (_clients.create(p, AiCredentials(apiKey: key, serverUrl: cfg.ollamaUrl)), cfg);
  }
}

/// What came out of one request.
final class AssistantReply {
  const AssistantReply({required this.text, this.proposalIds = const [], this.inputTokens = 0, this.outputTokens = 0});
  final String text;
  final List<int> proposalIds;
  final int inputTokens;
  final int outputTokens;
}

/// One line per request in the activity log, so the user can follow what it costs (F-AI-10).
final class LogAiRequestUseCase {
  const LogAiRequestUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call(AssistantConfig cfg, String message, {bool ok = true}) => _repo.addLog(
    ToolCallLog(
      at: DateTime.now(),
      tool: '${cfg.provider!.label} · ${cfg.model}',
      kind: ToolKind.system,
      ok: ok,
      message: message,
    ),
  );

  Future<void> usage(AssistantConfig cfg, AssistantReply r) =>
      call(cfg, '${r.inputTokens} tokens in, ${r.outputTokens} out');
}

/// Sends a request and runs the tools the model asks for until it has an answer (F-AI-03).
/// Tools only read or propose, so nothing in here changes user data.
final class RunAssistantUseCase {
  const RunAssistantUseCase(this._conversation, this._tools);
  final AiConversation _conversation;
  final AiToolProvider _tools;

  /// Stops a model that keeps calling tools; every round costs the user money.
  static const maxRounds = 16;

  Future<AssistantReply> call(
    String text, {
    List<AiAttachment> attachments = const [],
    String? sourceFile,
    void Function(String tool)? onTool,
    void Function(int proposalId)? onProposal,
  }) async {
    final mark = _conversation.mark;
    final proposals = <int>[];
    var input = 0, output = 0;
    try {
      var turn = await _conversation.send(text, attachments: attachments);
      for (var round = 0; ; round++) {
        input += turn.inputTokens;
        output += turn.outputTokens;
        if (turn.calls.isEmpty) {
          return AssistantReply(text: turn.text, proposalIds: proposals, inputTokens: input, outputTokens: output);
        }
        if (round == maxRounds) {
          throw const AiException('Stopped: the AI needed too many steps.', code: ErrorCode.tooManySteps);
        }
        final outputs = <AiToolOutput>[];
        for (final c in turn.calls) {
          onTool?.call(c.name);
          final r = c.args == null
              ? const AiToolResult('The arguments were not a valid JSON object.', isError: true)
              : await _tools.callTool(c.name, c.args!, sourceFile: sourceFile);
          if (r.proposalId != null) {
            proposals.add(r.proposalId!);
            onProposal?.call(r.proposalId!);
          }
          outputs.add(AiToolOutput(c, r));
        }
        turn = await _conversation.sendToolOutputs(outputs);
      }
    } catch (_) {
      _conversation.rewind(mark);
      rethrow;
    }
  }
}
