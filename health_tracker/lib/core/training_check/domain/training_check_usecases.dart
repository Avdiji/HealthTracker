import '../../approvals/domain/proposal_entity.dart';
import '../../approvals/domain/proposal_repo.dart';
import '../../approvals/domain/record_type.dart';
import '../../assistant/domain/assistant_repo.dart';
import '../../exercises/domain/exercise_repo.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import 'training_check_entity.dart';
import 'training_check_repo.dart';

/// Whether there is enough to judge: one exercise with [TrainingCheck.minSessions] logged sessions. Decided in the app,
/// so finding out costs nothing.
final class HasTrainingDataUseCase {
  const HasTrainingDataUseCase(this._sessions);
  final SessionRepo _sessions;

  /// With [session] only its exercises count.
  Future<bool> call({Session? session}) async {
    final ids = session?.sets.map((s) => s.exerciseId).toSet();
    final counts = await _sessions.sessionCounts();
    return counts.entries.any((e) => e.value >= TrainingCheck.minSessions && (ids == null || ids.contains(e.key)));
  }
}

/// What the AI is told to go through: every exercise with enough data, so none depends on its choice.
final class TrainingCheckParamsUseCase {
  const TrainingCheckParamsUseCase(this._sessions, this._exercises);
  final SessionRepo _sessions;
  final ExerciseRepo _exercises;

  Future<Map<String, String>> call() async {
    final counts = await _sessions.sessionCounts();
    return {
      'exercises': [
        for (final e in await _exercises.getAll())
          if ((counts[e.id] ?? 0) >= TrainingCheck.minSessions) '${e.name} (id ${e.id})',
      ].join(', '),
    };
  }
}

/// Whether the automatic check should run after [Session]: switched on, due, allowed, no training or intake target
/// proposal waiting for review, and enough data.
final class ShouldCheckTrainingUseCase {
  const ShouldCheckTrainingUseCase(this._checks, this._assistant, this._proposals, this._hasData);
  final TrainingCheckRepo _checks;
  final AssistantRepo _assistant;
  final ProposalRepo _proposals;
  final HasTrainingDataUseCase _hasData;

  Future<bool> call(Session finished, DateTime now) async {
    if (!(await _checks.get()).isDue(now)) return false;
    if (!(await _assistant.getConfig()).isReady) return false;
    if (!(await _assistant.getPolicy()).allowsTrainingCheck) return false;
    if ((await _proposals.getPending()).any(isPartOfCheck)) return false;
    return _hasData(session: finished);
  }

  static bool isPartOfCheck(Proposal p) => switch (p.kind) {
    ProposalKind.exercises || ProposalKind.workout || ProposalKind.workoutPlan || ProposalKind.intakeTargets => true,
    ProposalKind.edit || ProposalKind.delete => (p.payload['items'] as List? ?? const []).any(
      (i) => i is Map && (i['type'] == RecordType.workout.id || i['type'] == RecordType.exercise.id),
    ),
    _ => false,
  };
}
