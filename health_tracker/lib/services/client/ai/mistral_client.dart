import 'package:dio/dio.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../core/assistant/domain/ai_provider_entity.dart';
import '../../../core/assistant/domain/ai_tools.dart';
import '../../../utils/exceptions/app_exception.dart';
import 'ai_http.dart';
import 'base_conversation.dart';

/// Mistral chat completions. PDFs go in as `document_url`; Mistral reads their text first.
final class MistralClient implements AiClient {
  MistralClient(String apiKey, {Dio? dio})
    : _http = AiHttp(
        provider: AiProvider.mistral.label,
        baseUrl: 'https://api.mistral.ai',
        headers: {'Authorization': 'Bearer $apiKey'},
        dio: dio,
      );
  final AiHttp _http;

  @override
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []}) =>
      _MistralConversation(_http, model, system, tools);

  @override
  Future<List<String>> listModels() async {
    final r = await _http.get('/v1/models');
    bool can(Map<Object?, Object?> m, String c) => (m['capabilities'] as Map?)?[c] == true;
    return {
      for (final m in r['data'] as List? ?? const [])
        if (can(m as Map, 'completion_chat') && can(m, 'function_calling')) m['id'] as String,
    }.toList()..sort();
  }

  @override
  Future<String> suggestModel() async => AiProvider.mistral.defaultModel!;
}

final class _MistralConversation extends BaseConversation {
  _MistralConversation(this._http, this._model, this._system, this._tools);
  final AiHttp _http;
  final String _model;
  final String _system;
  final List<AiToolSpec> _tools;

  @override
  List<Map<String, dynamic>> userItems(String text, List<AiAttachment> attachments) => [
    {
      'role': 'user',
      'content': [
        for (final a in attachments)
          a.isPdf
              ? {'type': 'document_url', 'document_url': BaseConversation.dataUrl(a)}
              : {'type': 'image_url', 'image_url': BaseConversation.dataUrl(a)},
        {'type': 'text', 'text': text},
      ],
    },
  ];

  @override
  List<Map<String, dynamic>> toolItems(List<AiToolOutput> outputs) => [
    for (final o in outputs)
      {'role': 'tool', 'tool_call_id': o.call.id, 'name': o.call.name, 'content': BaseConversation.outputText(o)},
  ];

  @override
  Future<(List<Map<String, dynamic>>, AiTurn)> request(List<Map<String, dynamic>> items, CancelToken cancel) async {
    final r = await _http.post('/v1/chat/completions', {
      'model': _model,
      'max_tokens': aiMaxOutputTokens,
      'messages': [
        {'role': 'system', 'content': _system},
        ...items,
      ],
      if (_tools.isNotEmpty) 'tools': functionTools(_tools),
    }, cancel: cancel);
    final choice = (r['choices'] as List?)?.firstOrNull as Map?;
    final msg = (choice?['message'] as Map?)?.cast<String, dynamic>();
    if (msg == null) {
      throw const AiException('Mistral sent an empty answer.', code: ErrorCode.answerUnusable, args: ['Mistral']);
    }
    if (choice!['finish_reason'] == 'length' || choice['finish_reason'] == 'model_length') {
      throw BaseConversation.cutOff;
    }
    final calls = msg['tool_calls'] as List? ?? const [];
    final usage = r['usage'] as Map? ?? const {};
    return (
      [
        {'role': 'assistant', 'content': msg['content'] ?? '', if (calls.isNotEmpty) 'tool_calls': calls},
      ],
      AiTurn(
        text: _text(msg['content']),
        calls: [
          for (final c in calls)
            AiToolCall(
              id: (c as Map)['id'] as String,
              name: (c['function'] as Map)['name'] as String,
              args: BaseConversation.args((c['function'] as Map)['arguments']),
            ),
        ],
        inputTokens: (usage['prompt_tokens'] as num?)?.toInt() ?? 0,
        outputTokens: (usage['completion_tokens'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  /// A string, or a list of chunks where only the text ones are the answer.
  static String _text(Object? content) => switch (content) {
    final String s => s.trim(),
    final List<Object?> l => [
      for (final c in l)
        if (c is Map && c['type'] == 'text') c['text'],
    ].join().trim(),
    _ => '',
  };
}

/// `{type: function, function: {…}}`, the tool format of Mistral and Ollama.
List<Map<String, dynamic>> functionTools(List<AiToolSpec> tools) => [
  for (final t in tools)
    {
      'type': 'function',
      'function': {'name': t.name, 'description': t.description, 'parameters': t.schema},
    },
];
