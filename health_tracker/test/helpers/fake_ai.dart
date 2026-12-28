import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:health_tracker/core/assistant/domain/ai_client.dart';
import 'package:health_tracker/core/assistant/domain/ai_provider_entity.dart';
import 'package:health_tracker/core/assistant/domain/ai_tools.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_repo.dart';
import 'package:health_tracker/services/storage/secure_storage_service.dart';

/// Answers HTTP requests from a list and records what was sent.
final class FakeHttp implements HttpClientAdapter {
  FakeHttp(this.answers);

  /// (status, JSON body), in order.
  final List<(int, Object)> answers;
  final requests = <RequestOptions>[];
  final bodies = <Map<String, dynamic>>[];

  Dio get dio => Dio()..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    requests.add(o);
    bodies.add(o.data is Map ? (jsonDecode(jsonEncode(o.data)) as Map).cast<String, dynamic>() : const {});
    final (status, json) = answers.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A model that follows a script. An [Exception] in the script is thrown.
final class FakeAi implements AiClient, AiConversation, AiClientFactory {
  FakeAi(this.script);
  final List<Object> script;
  final sent = <String>[];
  final attachments = <AiAttachment>[];
  final outputs = <AiToolOutput>[];
  AiCredentials? credentials;
  int _mark = 0;

  Future<AiTurn> _next() async {
    final x = script.removeAt(0);
    if (x is! AiTurn) throw x;
    _mark++;
    return x;
  }

  @override
  AiClient create(AiProvider provider, AiCredentials c) {
    credentials = c;
    return this;
  }

  @override
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []}) => this;

  @override
  Future<AiTurn> send(String text, {List<AiAttachment> attachments = const []}) {
    sent.add(text);
    this.attachments.addAll(attachments);
    return _next();
  }

  @override
  Future<AiTurn> sendToolOutputs(List<AiToolOutput> o) {
    outputs.addAll(o);
    return _next();
  }

  @override
  Future<List<String>> listModels() async => ['fake-1'];
  @override
  Future<String> suggestModel() async => 'fake-1';
  @override
  int get mark => _mark;
  @override
  void rewind(int mark) => _mark = mark;
  @override
  void cancel() {}
}

final class FakeSecureStorage implements SecureStorageService {
  final keys = <String, String>{};
  @override
  Future<String?> apiKey(String provider) async => keys[provider];
  @override
  Future<void> saveApiKey(String provider, String? key) async {
    if (key == null) {
      keys.remove(provider);
    } else {
      keys[provider] = key;
    }
  }
}

/// Makes Claude the active provider.
Future<void> setUpFakeAi(AssistantRepo repo) async {
  await repo.saveApiKey(AiProvider.claude, 'k');
  await repo.saveConfig(const AssistantConfig(provider: AiProvider.claude, models: {AiProvider.claude: 'fake-1'}));
}
