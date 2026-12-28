/// The AI services the user can choose from (F-AI-02). The user brings their own API key; Ollama also runs without one.
enum AiProvider {
  claude('Claude', keyUrl: 'https://platform.claude.com/settings/keys', defaultModel: 'claude-sonnet-5-6'),
  openai('ChatGPT', keyUrl: 'https://platform.openai.com/api-keys', defaultModel: 'gpt-6.2-sol'),
  mistral('Mistral', keyUrl: 'https://console.mistral.ai/api-keys', defaultModel: 'mistral-large-4-0'),
  ollama('Ollama', keyUrl: 'https://ollama.com/settings/keys');

  const AiProvider(this.label, {required this.keyUrl, this.defaultModel});
  final String label;

  /// Where the user creates an API key.
  final String keyUrl;

  /// Null for Ollama: the model is picked from what the server has installed.
  final String? defaultModel;

  bool get needsKey => this != AiProvider.ollama;
  bool get hasServerUrl => this == AiProvider.ollama;
}
