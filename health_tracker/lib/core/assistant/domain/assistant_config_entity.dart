import 'ai_provider_entity.dart';

/// Which AI is used. API keys are not in here, they live in secure storage.
final class AssistantConfig {
  const AssistantConfig({this.provider, this.models = const {}, this.ollamaUrl});

  /// The active provider; null = AI is off (F-AI-01).
  final AiProvider? provider;

  /// Chosen model per provider. A provider is set up when it has an entry here.
  final Map<AiProvider, String> models;
  final String? ollamaUrl;

  bool isSetUp(AiProvider p) => models.containsKey(p);
  bool get isReady => provider != null && isSetUp(provider!);
  String? get model => models[provider];

  AssistantConfig activate(AiProvider? p) => AssistantConfig(provider: p, models: models, ollamaUrl: ollamaUrl);

  AssistantConfig withModel(AiProvider p, String model, {String? ollamaUrl}) =>
      AssistantConfig(provider: provider, models: {...models, p: model}, ollamaUrl: ollamaUrl ?? this.ollamaUrl);

  /// Forgets [p]; turns AI off when it was the active one.
  AssistantConfig without(AiProvider p) => AssistantConfig(
    provider: provider == p ? null : provider,
    models: {...models}..remove(p),
    ollamaUrl: p == AiProvider.ollama ? null : ollamaUrl,
  );

  Map<String, dynamic> toJson() => {
    'provider': provider?.name,
    'models': {for (final e in models.entries) e.key.name: e.value},
    'ollama_url': ollamaUrl,
  };

  /// Settings of the old Claude relay have none of these keys and read as "off".
  factory AssistantConfig.fromJson(Map<String, dynamic> j) => AssistantConfig(
    provider: AiProvider.values.asNameMap()[j['provider']],
    models: {
      for (final e in (j['models'] as Map? ?? const {}).entries)
        ?AiProvider.values.asNameMap()[e.key]: e.value as String,
    },
    ollamaUrl: j['ollama_url'] as String?,
  );
}
