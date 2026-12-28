import 'dart:typed_data';

import 'ai_provider_entity.dart';
import 'ai_tools.dart';

/// An image or PDF sent along with a request. Text files are put into the prompt instead.
final class AiAttachment {
  const AiAttachment({required this.name, required this.mimeType, required this.bytes});
  final String name;
  final String mimeType;
  final Uint8List bytes;

  bool get isPdf => mimeType == 'application/pdf';
  bool get isImage => mimeType.startsWith('image/');
}

final class AiToolCall {
  const AiToolCall({required this.id, required this.name, required this.args});
  final String id;
  final String name;

  /// Null when the model sent arguments that are not a JSON object.
  final Map<String, dynamic>? args;
}

final class AiToolOutput {
  const AiToolOutput(this.call, this.result);
  final AiToolCall call;
  final AiToolResult result;
}

/// One answer of the model: text, tool calls, or both.
final class AiTurn {
  const AiTurn({this.text = '', this.calls = const [], this.inputTokens = 0, this.outputTokens = 0});
  final String text;
  final List<AiToolCall> calls;
  final int inputTokens;
  final int outputTokens;
}

/// A running exchange with one model. Keeps the provider's own message format, so nothing gets lost between turns.
abstract interface class AiConversation {
  Future<AiTurn> send(String text, {List<AiAttachment> attachments = const []});
  Future<AiTurn> sendToolOutputs(List<AiToolOutput> outputs);

  /// Position in the history. [rewind] goes back to it after a failed request, so the user can simply retry.
  int get mark;
  void rewind(int mark);

  /// Aborts the request in flight and refuses new ones.
  void cancel();
}

/// Access to one provider with one set of credentials.
abstract interface class AiClient {
  AiConversation start({required String model, required String system, List<AiToolSpec> tools = const []});

  /// Model ids that can be used for chat.
  Future<List<String>> listModels();

  /// The model to use when the user has not chosen one.
  Future<String> suggestModel();
}

/// Key and server of one provider.
final class AiCredentials {
  const AiCredentials({this.apiKey, this.serverUrl});
  final String? apiKey;
  final String? serverUrl;
}

abstract interface class AiClientFactory {
  AiClient create(AiProvider provider, AiCredentials credentials);
}
