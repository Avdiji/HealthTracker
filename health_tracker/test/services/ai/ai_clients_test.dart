import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/domain/ai_client.dart';
import 'package:health_tracker/core/assistant/domain/ai_tools.dart';
import 'package:health_tracker/services/client/ai/ai_http.dart';
import 'package:health_tracker/services/client/ai/claude_client.dart';
import 'package:health_tracker/services/client/ai/mistral_client.dart';
import 'package:health_tracker/services/client/ai/ollama_client.dart';
import 'package:health_tracker/services/client/ai/openai_client.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

import '../../helpers/fake_ai.dart';

const _tools = [
  AiToolSpec(name: 'get_x', description: 'X', schema: {'type': 'object', 'properties': <String, Object>{}}),
];
final _photo = AiAttachment(name: 'p.jpg', mimeType: 'image/jpeg', bytes: Uint8List.fromList([1, 2, 3]));
final _pdf = AiAttachment(name: 'r.pdf', mimeType: 'application/pdf', bytes: Uint8List.fromList([4, 5]));
final _photo64 = base64Encode([1, 2, 3]);
final _pdf64 = base64Encode([4, 5]);

/// Question with photo and PDF → tool call → tool result → answer.
Future<AiTurn> _roundTrip(AiClient client, {bool pdf = true}) async {
  final c = client.start(model: 'm', system: 'sys', tools: _tools);
  final first = await c.send('hi', attachments: [_photo, if (pdf) _pdf]);
  expect(first.calls.single.name, 'get_x');
  expect(first.calls.single.args, {'a': 1});
  return c.sendToolOutputs([AiToolOutput(first.calls.single, const AiToolResult('nope', isError: true))]);
}

void main() {
  test('Claude: headers, attachments, unchanged thinking blocks, tool results', () async {
    final content = [
      {'type': 'thinking', 'thinking': '', 'signature': 'sig'},
      {
        'type': 'tool_use',
        'id': 't1',
        'name': 'get_x',
        'input': {'a': 1},
      },
    ];
    final http = FakeHttp([
      (200, {'stop_reason': 'tool_use', 'content': content, 'usage': <String, int>{}}),
      (
        200,
        {
          'stop_reason': 'end_turn',
          'content': [
            {'type': 'text', 'text': 'Done'},
          ],
          'usage': {'input_tokens': 5, 'cache_read_input_tokens': 7, 'output_tokens': 2},
        },
      ),
    ]);
    final turn = await _roundTrip(ClaudeClient('key', dio: http.dio));
    expect((turn.text, turn.inputTokens, turn.outputTokens), ('Done', 12, 2));
    expect(turn.calls, isEmpty);
    expect(http.requests.first.uri.toString(), 'https://api.anthropic.com/v1/messages');
    expect(http.requests.first.headers, containsPair('x-api-key', 'key'));
    expect(http.requests.first.headers, contains('anthropic-version'));
    final parts = http.bodies.first['messages'][0]['content'] as List;
    expect(parts[0]['source'], {'type': 'base64', 'media_type': 'image/jpeg', 'data': _photo64});
    expect(parts[1]['type'], 'document');
    final messages = http.bodies.last['messages'] as List;
    expect(messages[1], {'role': 'assistant', 'content': content});
    expect(messages[2]['content'][0], {
      'type': 'tool_result',
      'tool_use_id': 't1',
      'content': 'nope',
      'is_error': true,
    });
  });

  test('ChatGPT: Responses API without storage, output items replayed', () async {
    final output = [
      {'type': 'reasoning', 'id': 'r', 'encrypted_content': 'x', 'summary': <Object>[]},
      {'type': 'function_call', 'id': 'f', 'call_id': 'c1', 'name': 'get_x', 'arguments': '{"a":1}'},
    ];
    final http = FakeHttp([
      (200, {'status': 'completed', 'output': output}),
      (
        200,
        {
          'status': 'completed',
          'output': [
            {
              'type': 'message',
              'content': [
                {'type': 'output_text', 'text': 'Done'},
              ],
            },
          ],
          'usage': {'input_tokens': 3, 'output_tokens': 4},
        },
      ),
    ]);
    final turn = await _roundTrip(OpenAiClient('key', dio: http.dio));
    expect((turn.text, turn.inputTokens, turn.outputTokens), ('Done', 3, 4));
    expect(http.requests.first.uri.toString(), 'https://api.openai.com/v1/responses');
    expect(http.requests.first.headers['Authorization'], 'Bearer key');
    expect(http.bodies.first['store'], false);
    expect(http.bodies.first['tools'][0], containsPair('strict', false));
    expect(http.bodies.first['input'][0]['content'][0]['image_url'], 'data:image/jpeg;base64,$_photo64');
    expect(http.bodies.first['input'][0]['content'][1]['file_data'], 'data:application/pdf;base64,$_pdf64');
    expect((http.bodies.last['input'] as List).sublist(1, 3), output);
    expect(http.bodies.last['input'][3], {'type': 'function_call_output', 'call_id': 'c1', 'output': 'Error: nope'});
  });

  test('Mistral: string arguments, document_url, chunked answer', () async {
    final calls = [
      {
        'id': 'abc123def',
        'type': 'function',
        'function': {'name': 'get_x', 'arguments': '{"a":1}'},
      },
    ];
    final http = FakeHttp([
      (
        200,
        {
          'choices': [
            {
              'finish_reason': 'tool_calls',
              'message': {'role': 'assistant', 'content': '', 'tool_calls': calls},
            },
          ],
        },
      ),
      (
        200,
        {
          'choices': [
            {
              'finish_reason': 'stop',
              'message': {
                'role': 'assistant',
                'content': [
                  {'type': 'thinking', 'thinking': <Object>[]},
                  {'type': 'text', 'text': 'Done'},
                ],
                'tool_calls': null,
              },
            },
          ],
        },
      ),
    ]);
    final turn = await _roundTrip(MistralClient('key', dio: http.dio));
    expect(turn.text, 'Done');
    expect(http.bodies.first['messages'][0], {'role': 'system', 'content': 'sys'});
    final parts = http.bodies.first['messages'][1]['content'] as List;
    expect(parts[0]['image_url'], startsWith('data:image/jpeg;base64,'));
    expect(parts[1]['type'], 'document_url');
    expect(http.bodies.last['messages'][3], {
      'role': 'tool',
      'tool_call_id': 'abc123def',
      'name': 'get_x',
      'content': 'Error: nope',
    });
  });

  test('Ollama: own server without key, raw images, checks for vision, refuses PDFs', () async {
    final http = FakeHttp([
      (
        200,
        {
          'capabilities': ['tools', 'vision'],
        },
      ),
      (
        200,
        {
          'message': {
            'role': 'assistant',
            'content': '',
            'tool_calls': [
              {
                'function': {
                  'name': 'get_x',
                  'arguments': {'a': 1},
                },
              },
            ],
          },
        },
      ),
      (
        200,
        {
          'message': {'role': 'assistant', 'content': 'Done'},
          'done_reason': 'stop',
        },
      ),
    ]);
    final turn = await _roundTrip(OllamaClient('http://10.0.0.2:11434', dio: http.dio), pdf: false);
    expect(turn.text, 'Done');
    expect(http.requests.last.uri.toString(), 'http://10.0.0.2:11434/api/chat');
    expect(http.requests.last.headers, isNot(contains('Authorization')));
    expect(http.bodies[1]['stream'], false);
    expect(http.bodies[1]['options']['num_ctx'], greaterThan(4096));
    expect(http.bodies[1]['messages'][1]['images'], [_photo64]);

    final blind = FakeHttp([
      (
        200,
        {
          'capabilities': ['tools'],
        },
      ),
    ]);
    final c = OllamaClient('http://x', dio: blind.dio).start(model: 'm', system: '');
    await expectLater(c.send('hi', attachments: [_photo]), throwsA(isA<AiException>()));
    await expectLater(c.send('hi', attachments: [_pdf]), throwsA(isA<AiException>()));
  });

  test('Ollama suggests a model with tools and vision', () async {
    final http = FakeHttp([
      (
        200,
        {
          'models': [
            {'name': 'a'},
            {'name': 'b'},
            {'name': 'c'},
          ],
        },
      ),
      (
        200,
        {
          'capabilities': ['completion', 'vision'],
        },
      ),
      (
        200,
        {
          'capabilities': ['tools'],
        },
      ),
      (
        200,
        {
          'capabilities': ['tools', 'vision'],
        },
      ),
    ]);
    expect(await OllamaClient('http://x', dio: http.dio).suggestModel(), 'c');
  });

  group('errors', () {
    AiHttp http(FakeHttp f) =>
        AiHttp(provider: 'P', baseUrl: 'https://x', dio: f.dio, retryDelays: const [Duration.zero, Duration.zero]);

    test('a busy server is retried, a wrong key and missing credit are not', () async {
      final busy = FakeHttp([
        (529, <String, Object>{}),
        (429, <String, Object>{}),
        (200, {'ok': true}),
      ]);
      expect(await http(busy).post('/a', const {}), {'ok': true});

      final key = FakeHttp([
        (
          401,
          {
            'error': {'message': 'bad key sk-secret'},
          },
        ),
      ]);
      await expectLater(
        http(key).post('/a', const {}),
        throwsA(isA<AuthException>().having((e) => e.message, 'message', isNot(contains('sk-secret')))),
      );

      final credit = FakeHttp([
        (
          429,
          {
            'error': {'message': 'You exceeded your quota', 'code': 'insufficient_quota'},
          },
        ),
      ]);
      await expectLater(
        http(credit).post('/a', const {}),
        throwsA(isA<AiException>().having((e) => e.message, 'message', contains('no credit'))),
      );
      expect(credit.requests, hasLength(1));
    });

    test('a failed request leaves the history untouched', () async {
      final f = FakeHttp([
        (
          400,
          {
            'error': {'message': 'broken'},
          },
        ),
        (200, {'stop_reason': 'end_turn', 'content': <Object>[]}),
      ]);
      final c = ClaudeClient('k', dio: f.dio).start(model: 'm', system: '');
      await expectLater(c.send('one'), throwsA(isA<AiException>()));
      expect(c.mark, 0);
      await c.send('two');
      expect(f.bodies.last['messages'], hasLength(1));
    });

    test('a cut-off or declined answer is an error', () async {
      for (final reason in ['max_tokens', 'refusal']) {
        final f = FakeHttp([
          (200, {'stop_reason': reason, 'content': <Object>[]}),
        ]);
        final c = ClaudeClient('k', dio: f.dio).start(model: 'm', system: '');
        await expectLater(c.send('x'), throwsA(isA<AiException>()));
      }
    });
  });
}
