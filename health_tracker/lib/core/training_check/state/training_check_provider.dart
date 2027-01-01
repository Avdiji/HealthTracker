import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/exceptions/exception_mapper.dart';
import '../../approvals/data/proposal_repo_impl.dart';
import '../../assistant/data/assistant_repo_impl.dart';
import '../../assistant/data/tools/tool_registry.dart';
import '../../assistant/domain/ai_task_entity.dart';
import '../../assistant/domain/assistant_config_entity.dart';
import '../../assistant/domain/assistant_usecases.dart';
import '../../assistant/state/assistant_provider.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../data/training_check_repo_impl.dart';
import '../domain/training_check_entity.dart';
import '../domain/training_check_usecases.dart';

final trainingCheckProvider = StreamProvider<TrainingCheck>((ref) => ref.watch(trainingCheckRepoProvider).watch());

final hasTrainingDataProvider = Provider((ref) => HasTrainingDataUseCase(ref.watch(sessionRepoProvider)));

final trainingCheckParamsProvider = Provider(
  (ref) => TrainingCheckParamsUseCase(ref.watch(sessionRepoProvider), ref.watch(exerciseRepoProvider)),
);

final shouldCheckTrainingProvider = Provider(
  (ref) => ShouldCheckTrainingUseCase(
    ref.watch(trainingCheckRepoProvider),
    ref.watch(assistantRepoProvider),
    ref.watch(proposalRepoProvider),
    ref.watch(hasTrainingDataProvider),
  ),
);

/// Runs the automatic check after a finished workout (F-WO-14). The results wait in the approvals inbox; nothing else
/// of it is shown, and failures only go to the AI activity log.
final class TrainingCheckRunner {
  TrainingCheckRunner(this._ref);
  final Ref _ref;
  bool _running = false;
  Future<void> _last = Future.value();

  /// Completes when the last check ended, for a caller that has to keep the database open until then.
  Future<void> get done => _last;

  /// Never throws: the workout is saved already.
  Future<void> afterWorkout(Session finished) => _last = _check(finished);

  Future<void> _check(Session finished) async {
    if (_running) return;
    _running = true;
    AssistantConfig? cfg;
    try {
      if (!await _ref.read(shouldCheckTrainingProvider)(finished, DateTime.now())) return;
      final (client, config) = await _ref.read(getActiveClientProvider)();
      cfg = config;
      final tools = _ref.read(toolRegistryProvider);
      final conversation = client.start(
        model: config.model!,
        system: tools.instructions,
        tools: await tools.listTools(),
      );
      final reply = await RunAssistantUseCase(conversation, tools)(
        aiTaskInstruction(AiTaskKind.trainingCheck, await _ref.read(trainingCheckParamsProvider)()),
      );
      await _ref.read(trainingCheckRepoProvider).markRun(DateTime.now());
      await LogAiRequestUseCase(_ref.read(assistantRepoProvider)).usage(config, reply);
    } catch (e) {
      // Not marked as run, so the next workout tries again.
      try {
        if (cfg != null) {
          await LogAiRequestUseCase(_ref.read(assistantRepoProvider))(cfg, ExceptionMapper.message(e), ok: false);
        }
      } catch (_) {}
    } finally {
      _running = false;
    }
  }
}

final trainingCheckRunnerProvider = Provider((ref) => TrainingCheckRunner(ref));
