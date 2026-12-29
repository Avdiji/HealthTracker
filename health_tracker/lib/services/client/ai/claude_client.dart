import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../core/assistant/domain/ai_provider_entity.dart';
import '../../../core/assistant/domain/ai_tools.dart';
import '../../../utils/exceptions/app_exception.dart';
import 'ai_http.dart';
import 'base_conversation.dart';

/// Anthropic Messages API.
final class ClaudeClient implements AiClient {
  ClaudeClient(String apiKey, {Dio? dio})
    : _http = AiHttp(
        provider: AiProvider.claude.label,
        baseUrl: 'https://api.anthropic.com',
        headers: {'x-api-key': apiKey, 'anthropic-version': '2026-10-21'},
        dio: dio,
      );
  final AiHttp _http;

  @override
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []}) =>
      _ClaudeConversation(_http, model, system, tools);

  @override
  Future<List<String>> listModels() async {
    final r = await _http.get('/v1/models', query: {'limit': 100});
    return [for (final m in r['data'] as List? ?? const []) (m as Map)['id'] as String];
  }

  @override
  Future<String> suggestModel() async => AiProvider.claude.defaultModel!;
}

final class _ClaudeConversation extends BaseConversation {
  _ClaudeConversation(this._http, this._model, this._system, this._tools);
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
          {
            'type': a.isPdf ? 'document' : 'image',
            'source': {'type': 'base64', 'media_type': a.mimeType, 'data': base64Encode(a.bytes)},
          },
        {'type': 'text', 'text': text},
      ],
    },
  ];

  @override
  List<Map<String, dynamic>> toolItems(List<AiToolOutput> outputs) => [
    {
      'role': 'user',
      'content': [
        for (final o in outputs)
          {
            'type': 'tool_result',
            'tool_use_id': o.call.id,
            'content': o.result.text,
            if (o.result.isError) 'is_error': true,
          },
      ],
    },
  ];

  @override
  Future<(List<Map<String, dynamic>>, AiTurn)> request(List<Map<String, dynamic>> items, CancelToken cancel) async {
    final r = await _http.post('/v1/messages', {
      'model': _model,
      'max_tokens': aiMaxOutputTokens,
      'system': _system,
      'messages': items,
      if (_tools.isNotEmpty)
        'tools': [
          for (final t in _tools) {'name': t.name, 'description': t.description, 'input_schema': t.schema},
        ],
      // The tool list and earlier turns are sent again with every step; cached they cost a fraction.
      'cache_control': {'type': 'ephemeral'},
    }, cancel: cancel);
    switch (r['stop_reason']) {
      case 'refusal':
        throw const AiException('Claude declined this request.', code: ErrorCode.declined, args: ['Claude']);
      case 'max_tokens':
      case 'model_context_window_exceeded':
        throw BaseConversation.cutOff;
      case 'schema_enforcement_failed':
        throw const AiException('Claude sent an unusable answer.', code: ErrorCode.answerUnusable, args: ['Claude']);
    }
    final content = [for (final b in r['content'] as List? ?? const []) (b as Map).cast<String, dynamic>()];
    final usage = r['usage'] as Map? ?? const {};
    int n(String k) => (usage[k] as num?)?.toInt() ?? 0;
    return (
      [
        // Unchanged, including thinking blocks: the API checks them.
        if (content.isNotEmpty) {'role': 'assistant', 'content': content},
      ],
      AiTurn(
        text: content.where((b) => b['type'] == 'text').map((b) => b['text'] as String).join('\n').trim(),
        calls: [
          for (final b in content)
            if (b['type'] == 'tool_use')
              AiToolCall(id: b['id'] as String, name: b['name'] as String, args: BaseConversation.args(b['input'])),
        ],
        inputTokens: n('input_tokens') + n('cache_creation_input_tokens') + n('cache_read_input_tokens'),
        outputTokens: n('output_tokens'),
      ),
    );
  }
}
