import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/mcp/relay_pairing_service.dart';
import '../../../utils/exceptions/exception_mapper.dart';
import '../data/assistant_repo_impl.dart';
import '../data/handoff/handoff_instruction_builder.dart';
import '../domain/assistant_usecases.dart';

/// Steps of the Claude setup wizard (F-AI-07).
enum WizardStep {
  need('What you need'),
  deploy('Deploy your relay'),
  pair('Pair this phone'),
  connector('Add the connector in Claude'),
  test('Test it');

  const WizardStep(this.title);
  final String title;
}

final class WizardState {
  const WizardState({this.relayUrl = '', this.pingMs, this.error, this.busy = false, this.connectorUrl, this.pairedAt});

  final String relayUrl;
  final int? pingMs;
  final String? error;
  final bool busy;
  final String? connectorUrl;
  final DateTime? pairedAt;

  WizardState copyWith({
    String? relayUrl,
    int? pingMs,
    String? error,
    bool clearError = false,
    bool? busy,
    String? connectorUrl,
    DateTime? pairedAt,
  }) => WizardState(
    relayUrl: relayUrl ?? this.relayUrl,
    pingMs: pingMs ?? this.pingMs,
    error: clearError ? null : error ?? this.error,
    busy: busy ?? this.busy,
    connectorUrl: connectorUrl ?? this.connectorUrl,
    pairedAt: pairedAt ?? this.pairedAt,
  );
}

final class SetupWizardNotifier extends Notifier<WizardState> {
  @override
  WizardState build() {
    Future.microtask(_restore);
    return const WizardState();
  }

  Future<void> _restore() async {
    final repo = ref.read(assistantRepoProvider);
    final cfg = await repo.getConfig();
    final url = await GetConnectorUrlUseCase(repo)();
    state = state.copyWith(relayUrl: cfg.relayUrl ?? state.relayUrl, connectorUrl: url);
  }

  void setRelayUrl(String v) =>
      state = WizardState(relayUrl: v, connectorUrl: state.connectorUrl, pairedAt: state.pairedAt);

  Future<bool> check() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final d = await CheckRelayUseCase(ref.read(relayClientProvider))(state.relayUrl);
      state = state.copyWith(busy: false, pingMs: d.inMilliseconds);
      return true;
    } catch (e) {
      state = state.copyWith(busy: false, error: ExceptionMapper.message(e));
      return false;
    }
  }

  Future<bool> pair({String? pairKey}) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final p = await PairUseCase(ref.read(assistantRepoProvider), ref.read(relayClientProvider))(
        state.relayUrl,
        pairKey: pairKey,
      );
      state = state.copyWith(busy: false, connectorUrl: p.connectorUrl, pairedAt: DateTime.now());
      return true;
    } catch (e) {
      state = state.copyWith(busy: false, error: ExceptionMapper.message(e));
      return false;
    }
  }

  Future<void> rotate() async {
    final url = await RotateConnectorTokenUseCase(ref.read(assistantRepoProvider))();
    state = state.copyWith(connectorUrl: url);
  }
}

final setupWizardProvider = NotifierProvider.autoDispose<SetupWizardNotifier, WizardState>(SetupWizardNotifier.new);

final createHandoffProvider = Provider(
  (ref) => CreateHandoffUseCase(ref.watch(assistantRepoProvider), ref.watch(handoffInstructionBuilderProvider)),
);
