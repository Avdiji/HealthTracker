import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../core/assistant/domain/ai_provider_entity.dart';
import 'claude_client.dart';
import 'mistral_client.dart';
import 'ollama_client.dart';
import 'openai_client.dart';

final class AiClientFactoryImpl implements AiClientFactory {
  const AiClientFactoryImpl();

  @override
  AiClient create(AiProvider provider, AiCredentials c) => switch (provider) {
    AiProvider.claude => ClaudeClient(c.apiKey!),
    AiProvider.openai => OpenAiClient(c.apiKey!),
    AiProvider.mistral => MistralClient(c.apiKey!),
    AiProvider.ollama => OllamaClient(c.serverUrl!, apiKey: c.apiKey),
  };
}

final aiClientFactoryProvider = Provider<AiClientFactory>((ref) => const AiClientFactoryImpl());
