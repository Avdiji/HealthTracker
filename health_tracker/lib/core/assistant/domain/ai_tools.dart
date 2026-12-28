/// What a provider needs to know about a tool.
final class AiToolSpec {
  const AiToolSpec({required this.name, required this.description, required this.schema});
  final String name;
  final String description;

  /// JSON schema of the arguments.
  final Map<String, dynamic> schema;
}

/// Result of one tool call, as sent back to the model.
final class AiToolResult {
  const AiToolResult(this.text, {this.isError = false, this.proposalId});
  final String text;
  final bool isError;

  /// Set when the call created a proposal.
  final int? proposalId;
}

/// The tools the app offers to a model. Implemented by the tool registry.
abstract interface class AiToolProvider {
  /// System prompt: data model and approval rule.
  String get instructions;
  Future<List<AiToolSpec>> listTools();

  /// [sourceFile] is the file the user attached to the request, linked to the proposals it leads to.
  Future<AiToolResult> callTool(String name, Map<String, dynamic> arguments, {String? sourceFile});
}
