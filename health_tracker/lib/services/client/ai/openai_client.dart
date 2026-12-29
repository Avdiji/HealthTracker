import 'package:dio/dio.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../core/assistant/domain/ai_provider_entity.dart';
import '../../../core/assistant/domain/ai_tools.dart';
import '../../../utils/exceptions/app_exception.dart';
import 'ai_http.dart';
import 'base_conversation.dart';

/// OpenAI Responses API; the current models only call tools there, not in Chat Completions.
/// `store: false`: OpenAI keeps no conversation, the app sends the whole history each time.
final class OpenAiClient implements AiClient {
  OpenAiClient(String apiKey, {Dio? dio})
    : _http = AiHttp(
        provider: AiProvider.openai.label,
        baseUrl: 'https://api.openai.com',
        headers: {'Authorization': 'Bearer $apiKey'},
        dio: dio,
      );
  final AiHttp _http;

  /// The list has no capabilities, so models for other jobs are left out by name.
  static final _notChat = RegExp(
    'audio|realtime|transcribe|tts|whisper|image|dall-e|sora|embedding|moderation|search|instruct|babbage|davinci|codex',
  );

  @override
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []}) =>
      _OpenAiConversation(_http, model, system, tools);

  @override
  Future<List<String>> listModels() async {
    final r = await _http.get('/v1/models');
    return [
      for (final m in r['data'] as List? ?? const [])
        if (!_notChat.hasMatch((m as Map)['id'] as String)) m['id'] as String,
    ]..sort((a, b) => b.compareTo(a));
  }

  @override
  Future<String> suggestModel() async => AiProvider.openai.defaultModel!;
}

final class _OpenAiConversation extends BaseConversation {
  _OpenAiConversation(this._http, this._model, this._system, this._tools);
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
              ? {'type': 'input_file', 'filename': a.name, 'file_data': BaseConversation.dataUrl(a)}
              : {'type': 'input_image', 'image_url': BaseConversation.dataUrl(a)},
        {'type': 'input_text', 'text': text},
      ],
    },
  ];

  @override
  List<Map<String, dynamic>> toolItems(List<AiToolOutput> outputs) => [
    for (final o in outputs)
      {'type': 'function_call_output', 'call_id': o.call.id, 'output': BaseConversation.outputText(o)},
  ];

  @override
  Future<(List<Map<String, dynamic>>, AiTurn)> request(List<Map<String, dynamic>> items, CancelToken cancel) async {
    final r = await _http.post('/v1/responses', {
      'model': _model,
      'instructions': _system,
      'input': items,
      'store': false,
      'max_output_tokens': aiMaxOutputTokens,
      if (_tools.isNotEmpty)
        'tools': [
          for (final t in _tools)
            {
              'type': 'function',
              'name': t.name,
              'description': t.description,
              'parameters': t.schema,
              // Strict mode would make every optional field required.
              'strict': false,
            },
        ],
    }, cancel: cancel);
    if (r['status'] == 'incomplete') {
      throw (r['incomplete_details'] as Map?)?['reason'] == 'content_filter'
          ? const AiException('ChatGPT declined this request.', code: ErrorCode.declined, args: ['ChatGPT'])
          : BaseConversation.cutOff;
    }
    if (r['status'] == 'failed') {
      throw const AiException('ChatGPT could not answer.', code: ErrorCode.answerUnusable, args: ['ChatGPT']);
    }
    final output = [for (final o in r['output'] as List? ?? const []) (o as Map).cast<String, dynamic>()];
    final usage = r['usage'] as Map? ?? const {};
    return (
      // Unchanged, including (encrypted) reasoning items.
      output,
      AiTurn(
        text: [
          for (final o in output)
            if (o['type'] == 'message')
              for (final c in o['content'] as List? ?? const []) ((c as Map)['text'] ?? c['refusal'] ?? '') as String,
        ].join('\n').trim(),
        calls: [
          for (final o in output)
            if (o['type'] == 'function_call')
              AiToolCall(
                id: o['call_id'] as String,
                name: o['name'] as String,
                args: BaseConversation.args(o['arguments']),
              ),
        ],
        inputTokens: (usage['input_tokens'] as num?)?.toInt() ?? 0,
        outputTokens: (usage['output_tokens'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
