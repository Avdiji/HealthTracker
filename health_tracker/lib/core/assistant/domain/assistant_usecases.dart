import 'dart:convert';
import 'dart:math';

import '../../../utils/exceptions/app_exception.dart';
import 'assistant_connection_entity.dart';
import 'assistant_repo.dart';
import 'handoff_entity.dart';
import 'pairing_entity.dart';

String _randomToken(int bytes) {
  final r = Random.secure();
  return base64Url.encode(List<int>.generate(bytes, (_) => r.nextInt(256))).replaceAll('=', '');
}

/// "health-relay.you.workers.dev/" → "https://health-relay.you.workers.dev"
String normalizeRelayUrl(String input) {
  var u = input.trim();
  if (u.isEmpty) throw const ValidationException('Paste the URL of your relay.');
  if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'https://$u';
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  final uri = Uri.tryParse(u);
  if (uri == null || uri.host.isEmpty) throw const ValidationException('That does not look like a URL.');
  return u;
}

final class CheckRelayUseCase {
  const CheckRelayUseCase(this._client);
  final RelayClient _client;

  Future<Duration> call(String url) => _client.ping(normalizeRelayUrl(url));
}

/// Pairs this phone with the relay and creates a fresh connector token (F-AI-06).
final class PairUseCase {
  const PairUseCase(this._repo, this._client);
  final AssistantRepo _repo;
  final RelayClient _client;

  Future<Pairing> call(String url, {String? pairKey}) async {
    final relay = normalizeRelayUrl(url);
    final (deviceId, secret) = await _client.pair(relay, pairKey: pairKey);
    final token = _randomToken(24);
    await _repo.saveSecrets(deviceSecret: secret, connectorToken: token);
    final cfg = await _repo.getConfig();
    await _repo.saveConfig(cfg.copyWith(relayUrl: relay, deviceId: deviceId, enabled: true));
    return Pairing(relayUrl: relay, deviceId: deviceId, deviceSecret: secret, connectorToken: token);
  }
}

/// New connector token: the old connector URL stops working immediately.
final class RotateConnectorTokenUseCase {
  const RotateConnectorTokenUseCase(this._repo);
  final AssistantRepo _repo;

  Future<String> call() async {
    final cfg = await _repo.getConfig();
    if (!cfg.isPaired) throw const ValidationException('Not paired yet.');
    final token = _randomToken(24);
    await _repo.saveSecrets(connectorToken: token);
    return Pairing.connectorUrlFor(cfg.relayUrl!, cfg.deviceId!, token);
  }
}

/// Disconnects and forgets the pairing. Claude loses access at once.
final class ForgetPairingUseCase {
  const ForgetPairingUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call() async {
    await _repo.clearSecrets();
    final cfg = await _repo.getConfig();
    await _repo.saveConfig(AssistantConfig(mode: cfg.mode, privacyAccepted: cfg.privacyAccepted));
  }
}

final class GetConnectorUrlUseCase {
  const GetConnectorUrlUseCase(this._repo);
  final AssistantRepo _repo;

  Future<String?> call() async {
    final cfg = await _repo.getConfig();
    final token = await _repo.connectorToken();
    if (!cfg.isPaired || token == null) return null;
    return Pairing.connectorUrlFor(cfg.relayUrl!, cfg.deviceId!, token);
  }
}

final class UpdateAssistantConfigUseCase {
  const UpdateAssistantConfigUseCase(this._repo);
  final AssistantRepo _repo;

  Future<void> call(AssistantConfig Function(AssistantConfig) f) async => _repo.saveConfig(f(await _repo.getConfig()));
}

/// Builds the instruction that goes along with a hand-off.
abstract interface class HandoffInstructionBuilder {
  String build(HandoffKind kind, String handoffId, Map<String, String> params);
}

/// Creates a hand-off record; the caller then shares file + instruction to the Claude app (F-AI-08).
final class CreateHandoffUseCase {
  const CreateHandoffUseCase(this._repo, this._builder);
  final AssistantRepo _repo;
  final HandoffInstructionBuilder _builder;

  Future<Handoff> call(HandoffKind kind, {String? filePath, Map<String, String> params = const {}}) async {
    final id = 'H-${_randomToken(6).replaceAll(RegExp(r'[-_]'), 'x').substring(0, 6)}';
    final h = Handoff(
      id: id,
      kind: kind,
      filePath: filePath,
      instruction: _builder.build(kind, id, params),
      createdAt: DateTime.now(),
    );
    await _repo.saveHandoff(h);
    return h;
  }
}
