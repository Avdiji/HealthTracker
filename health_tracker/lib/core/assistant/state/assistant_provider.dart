import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/client/ai/ai_client_factory.dart';
import '../../../utils/exceptions/exception_mapper.dart';
import '../data/assistant_repo_impl.dart';
import '../domain/ai_provider_entity.dart';
import '../domain/assistant_config_entity.dart';
import '../domain/assistant_usecases.dart';

final assistantConfigProvider = StreamProvider<AssistantConfig>(
  (ref) => ref.watch(assistantRepoProvider).watchConfig(),
);

/// AI features are offered once a provider is set up and active (F-AI-01).
final assistantAvailableProvider = Provider<bool>((ref) => ref.watch(assistantConfigProvider).value?.isReady ?? false);

final connectProviderProvider = Provider(
  (ref) => ConnectProviderUseCase(ref.watch(assistantRepoProvider), ref.watch(aiClientFactoryProvider)),
);
final activateProviderProvider = Provider((ref) => ActivateProviderUseCase(ref.watch(assistantRepoProvider)));
final setModelProvider = Provider((ref) => SetModelUseCase(ref.watch(assistantRepoProvider)));
final forgetProviderProvider = Provider((ref) => ForgetProviderUseCase(ref.watch(assistantRepoProvider)));
final getActiveClientProvider = Provider(
  (ref) => GetActiveClientUseCase(ref.watch(assistantRepoProvider), ref.watch(aiClientFactoryProvider)),
);

/// Input of the setup form. The key only stays in memory until the test succeeded.
final class AiSetupState {
  const AiSetupState({this.provider, this.apiKey = '', this.serverUrl = '', this.busy = false, this.error});

  /// Null = no AI.
  final AiProvider? provider;
  final String apiKey;
  final String serverUrl;
  final bool busy;
  final String? error;
}

final class AiSetupNotifier extends Notifier<AiSetupState> {
  @override
  AiSetupState build() => const AiSetupState();

  void select(AiProvider? p, {String serverUrl = ''}) => state = AiSetupState(provider: p, serverUrl: serverUrl);

  void setKey(String v) =>
      state = AiSetupState(provider: state.provider, apiKey: v, serverUrl: state.serverUrl, busy: state.busy);

  void setUrl(String v) =>
      state = AiSetupState(provider: state.provider, apiKey: state.apiKey, serverUrl: v, busy: state.busy);

  /// Tests and stores the input. Returns false and sets the error when that fails.
  Future<bool> connect() async {
    final s = state;
    if (s.provider == null) return true;
    if (s.busy) return false;
    AiSetupState next({bool busy = false, String? error}) =>
        AiSetupState(provider: s.provider, apiKey: s.apiKey, serverUrl: s.serverUrl, busy: busy, error: error);
    state = next(busy: true);
    try {
      await ref.read(connectProviderProvider)(s.provider!, apiKey: s.apiKey, serverUrl: s.serverUrl);
      if (ref.mounted) state = next();
      return true;
    } catch (e) {
      if (ref.mounted) state = next(error: ExceptionMapper.message(e));
      return false;
    }
  }
}

final aiSetupProvider = NotifierProvider.autoDispose<AiSetupNotifier, AiSetupState>(AiSetupNotifier.new);
