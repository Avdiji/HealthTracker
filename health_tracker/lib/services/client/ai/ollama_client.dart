import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../core/assistant/domain/ai_provider_entity.dart';
import '../../../core/assistant/domain/ai_tools.dart';
import '../../../utils/exceptions/app_exception.dart';
import 'ai_http.dart';
import 'base_conversation.dart';
import 'mistral_client.dart' show functionTools;

/// Ollama's own chat API: a server at home (no key) or ollama.com (key).
final class OllamaClient implements AiClient {
  OllamaClient(this.serverUrl, {String? apiKey, Dio? dio})
    : _http = AiHttp(
        provider: AiProvider.ollama.label,
        baseUrl: serverUrl,
        headers: {if (apiKey != null && apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey'},
        dio: dio,
      );
  final String serverUrl;
  final AiHttp _http;

  bool get _isCloud => Uri.parse(serverUrl).host.endsWith('ollama.com');

  @override
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []}) =>
      _OllamaConversation(this, model, system, tools);

  @override
  Future<List<String>> listModels() async {
    final r = await _http.get('/api/tags');
    return [for (final m in r['models'] as List? ?? const []) (m as Map)['name'] as String]..sort();
  }

  /// The first installed model that can use tools, preferring one that can also see photos.
  @override
  Future<String> suggestModel() async {
    final all = await listModels();
    if (all.isEmpty) {
      throw const AiException('No models on this server yet.', code: ErrorCode.ollamaNoModels);
    }
    String? tools;
    for (final m in all.take(20)) {
      final can = await capabilities(m);
      if (!can.contains('tools')) continue;
      if (can.contains('vision')) return m;
      tools ??= m;
    }
    return tools ?? all.first;
  }

  /// Empty when the server doesn't say.
  Future<Set<String>> capabilities(String model) async {
    final r = await _http.post('/api/show', {'model': model});
    return {for (final c in r['capabilities'] as List? ?? const []) c.toString()};
  }
}

final class _OllamaConversation extends BaseConversation {
  _OllamaConversation(this._client, this._model, this._system, this._tools);
  final OllamaClient _client;
  final String _model;
  final String _system;
  final List<AiToolSpec> _tools;

  /// Ollama's default context on a small GPU (4k) can't even hold the tool list.
  static const _contextTokens = 16384;

  @override
  Future<AiTurn> send(String text, {List<AiAttachment> attachments = const []}) async {
    if (attachments.any((a) => a.isPdf)) {
      throw const AiException('Ollama can\'t read PDFs.', code: ErrorCode.ollamaPdf);
    }
    if (attachments.isNotEmpty) {
      final can = await _client.capabilities(_model);
      if (can.isNotEmpty && !can.contains('vision')) {
        throw AiException('$_model can\'t see photos.', code: ErrorCode.modelNoVision, args: [_model]);
      }
    }
    return super.send(text, attachments: attachments);
  }

  @override
  List<Map<String, dynamic>> userItems(String text, List<AiAttachment> attachments) => [
    {
      'role': 'user',
      'content': text,
      if (attachments.isNotEmpty) 'images': [for (final a in attachments) base64Encode(a.bytes)],
    },
  ];

  /// Matched to the calls by their order; the API has no call ids.
  @override
  List<Map<String, dynamic>> toolItems(List<AiToolOutput> outputs) => [
    for (final o in outputs) {'role': 'tool', 'tool_name': o.call.name, 'content': BaseConversation.outputText(o)},
  ];

  @override
  Future<(List<Map<String, dynamic>>, AiTurn)> request(List<Map<String, dynamic>> items, CancelToken cancel) async {
    final r = await _client._http.post('/api/chat', {
      'model': _model,
      'stream': false,
      'messages': [
        {'role': 'system', 'content': _system},
        ...items,
      ],
      if (_tools.isNotEmpty) 'tools': functionTools(_tools),
      if (!_client._isCloud) 'options': {'num_ctx': _contextTokens},
    }, cancel: cancel);
    final msg = (r['message'] as Map?)?.cast<String, dynamic>();
    if (msg == null) {
      throw const AiException('Ollama sent an empty answer.', code: ErrorCode.answerUnusable, args: ['Ollama']);
    }
    if (r['done_reason'] == 'length') throw BaseConversation.cutOff;
    return (
      [msg],
      AiTurn(
        text: (msg['content'] as String? ?? '').trim(),
        calls: [
          for (final (i, c) in (msg['tool_calls'] as List? ?? const []).indexed)
            AiToolCall(
              id: '$i',
              name: ((c as Map)['function'] as Map)['name'] as String,
              args: BaseConversation.args((c['function'] as Map)['arguments']),
            ),
        ],
        inputTokens: (r['prompt_eval_count'] as num?)?.toInt() ?? 0,
        outputTokens: (r['eval_count'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
