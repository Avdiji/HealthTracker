/// Result of pairing this phone with a relay (F-AI-06).
final class Pairing {
  const Pairing({
    required this.relayUrl,
    required this.deviceId,
    required this.deviceSecret,
    required this.connectorToken,
  });

  final String relayUrl;
  final String deviceId;
  final String deviceSecret;
  final String connectorToken;

  /// URL the user adds as custom connector in Claude. Treat like a password.
  String get connectorUrl => connectorUrlFor(relayUrl, deviceId, connectorToken);

  static String connectorUrlFor(String relayUrl, String deviceId, String token) => '$relayUrl/mcp/$deviceId.$token';
}
