import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/data/proposal_repo_impl.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/assistant/domain/ai_client.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/exercises/data/exercise_repo_impl.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/nutrition/data/nutrition_repo_impl.dart';
import 'package:health_tracker/core/nutrition/domain/nutrition_goal_entity.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/training_check/data/training_check_repo_impl.dart';
import 'package:health_tracker/core/training_check/domain/training_check_entity.dart';
import 'package:health_tracker/core/training_check/domain/training_check_usecases.dart';
import 'package:health_tracker/core/training_check/state/training_check_provider.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';
import 'package:health_tracker/services/client/ai/ai_client_factory.dart';
import 'package:health_tracker/services/storage/secure_storage_service.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

import '../helpers/fake_ai.dart';
import '../helpers/test_container.dart';

void main() {
  const done = AiTurn(text: 'All good', inputTokens: 5, outputTokens: 2);

  /// Bench press 3 × 8 · 60 kg in the workout "Push" (both id 1), logged [sessions] times.
  Future<(ProviderContainer, FakeAi, Session)> setUpData(
    List<Object> script, {
    int sessions = 3,
    bool auto = true,
  }) async {
    final ai = FakeAi(script);
    final (c, db) = testContainer(
      overrides: [
        aiClientFactoryProvider.overrideWithValue(ai),
        secureStorageProvider.overrideWithValue(FakeSecureStorage()),
      ],
    );
    addTearDown(() => disposeAll(c, db));
    await setUpFakeAi(c.read(assistantRepoProvider));
    final bench = Exercise(
      id: await c.read(exerciseRepoProvider).save(const Exercise(name: 'Bench')),
      name: 'Bench',
    );
    await c
        .read(workoutRepoProvider)
        .save(
          Workout(
            name: 'Push',
            exercises: [WorkoutExercise(exercise: bench, targetReps: 8, targetWeight: 60)],
          ),
        );
    for (var i = sessions; i > 0; i--) {
      final at = DateTime.now().subtract(Duration(days: i));
      await c
          .read(sessionRepoProvider)
          .insert(
            Session(
              name: 'Push',
              workoutId: 1,
              startedAt: at,
              endedAt: at.add(const Duration(hours: 1)),
              sets: const [
                SetLog(
                  exerciseId: 1,
                  exerciseName: 'Bench',
                  trackingType: TrackingType.repsWeight,
                  exerciseOrder: 0,
                  setIndex: 0,
                  weight: 61,
                  reps: 8,
                ),
              ],
            ),
          );
    }
    if (auto) await c.read(trainingCheckRepoProvider).setAuto(true);
    final last = await c.read(sessionRepoProvider).byId(sessions);
    return (c, ai, last!);
  }

  test('due: only when on, and at most every 7 days', () {
    final now = DateTime(2027, 1, 10, 12);
    expect(const TrainingCheck().isDue(now), isFalse);
    expect(const TrainingCheck(auto: true).isDue(now), isTrue);
    expect(TrainingCheck(auto: true, lastRunAt: DateTime(2027, 1, 4)).isDue(now), isFalse);
    expect(TrainingCheck(auto: true, lastRunAt: DateTime(2027, 1, 3, 12)).isDue(now), isTrue);
    final read = TrainingCheck.fromJson(TrainingCheck(auto: true, lastRunAt: now).toJson());
    expect((read.auto, read.lastRunAt!.isAtSameMomentAs(now)), (true, true));
  });

  test(
    'after a workout the AI proposes new targets; nothing changes before approval, then the logger uses them',
    () async {
      final (c, ai, last) = await setUpData([
        const AiTurn(
          calls: [
            AiToolCall(
              id: '1',
              name: 'propose_edit',
              args: {
                'rationale': 'All reps reached three times.',
                'changes': [
                  {
                    'type': 'workout',
                    'id': 1,
                    'set': {
                      'exercises': [
                        {'exercise_id': 1, 'name': 'Bench', 'sets': 3, 'reps': 8, 'weight_kg': 62.5},
                      ],
                    },
                  },
                ],
              },
            ),
          ],
        ),
        done,
      ]);
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.outputs.single.result.isError, isFalse, reason: ai.outputs.single.result.text);
      final Proposal p = (await c.read(proposalRepoProvider).getPending()).single;
      expect(p.payload['rationale'], 'All reps reached three times.');
      expect((await c.read(workoutRepoProvider).byId(1))!.exercises.single.targetWeight, 60);

      final logger = c.read(activeSessionProvider.notifier);
      await logger.start(workout: await c.read(workoutRepoProvider).byId(1));
      expect((c.read(activeSessionProvider).weight, c.read(activeSessionProvider).newTarget), (61, false));
      await logger.discard();

      await c.read(approveProposalProvider)(p.id!);
      Future<Object?> newTarget() async {
        final r = await c.read(toolRegistryProvider).callTool('list_workouts', const {});
        final workout = ((jsonDecode(r.text) as Map)['workouts'] as List).single as Map;
        return ((workout['exercises'] as List).single as Map)['new_target'];
      }

      expect(await newTarget(), isTrue, reason: 'the AI must not judge a target that was not trained with yet');
      await logger.start(workout: await c.read(workoutRepoProvider).byId(1));
      expect((c.read(activeSessionProvider).weight, c.read(activeSessionProvider).newTarget), (62.5, true));
      // The next set follows what was really lifted.
      logger.setWeight(65);
      await logger.logSet();
      await logger.goTo(0);
      expect(c.read(activeSessionProvider).weight, 65);
      await logger.finish();
      expect(await newTarget(), isNull);

      await logger.start(workout: await c.read(workoutRepoProvider).byId(1));
      expect((c.read(activeSessionProvider).weight, c.read(activeSessionProvider).newTarget), (65, false));
    },
  );

  test('every exercise with enough data is named; an edit that changes nothing is refused', () async {
    AiToolCall edit(Map<String, dynamic> target) => AiToolCall(
      id: '1',
      name: 'propose_edit',
      args: {
        'changes': [
          {
            'type': 'workout',
            'id': 1,
            'set': {
              'exercises': [
                {'exercise_id': 1, 'name': 'Bench', 'sets': 3, 'reps': 8, 'weight_kg': 60, ...target},
              ],
            },
          },
        ],
      },
    );
    final (c, ai, last) = await setUpData([
      AiTurn(calls: [edit(const {})]),
      done,
      AiTurn(
        calls: [
          edit(const {'sets': 4}),
        ],
      ),
      done,
    ]);
    final repo = c.read(exerciseRepoProvider);
    await repo.save(const Exercise(name: 'Never done'));
    await c.read(trainingCheckRunnerProvider).afterWorkout(last);
    expect(ai.sent.single, contains('enough data: Bench (id 1). Go'));
    expect(ai.sent.single, stringContainsInOrder(['get_body_entries', 'get_energy_balance', 'rest days', 'cheat day']));
    expect(ai.outputs.single.result.text, contains('nothing would change'));
    expect(await c.read(proposalRepoProvider).getPending(), isEmpty);

    await c.read(trainingCheckRepoProvider).markRun(DateTime(2020));
    await c.read(trainingCheckRunnerProvider).afterWorkout(last);
    expect(await c.read(proposalRepoProvider).getPending(), hasLength(1));
  });

  test(
    'intake targets: proposed when they change, refused when they stay, and the AI sees since when they apply',
    () async {
      AiTurn targets(int kcal) => AiTurn(
        calls: [
          AiToolCall(
            id: '1',
            name: 'propose_intake_targets',
            args: {'kcal': kcal, 'protein_g': 160, 'rationale': 'Weight stands still.'},
          ),
        ],
      );
      final (c, ai, last) = await setUpData([targets(2900), done, targets(3050), done]);
      final food = c.read(nutritionRepoProvider);
      await food.saveGoal(const NutritionGoal(kcal: 2900, protein: 160, carbs: 340));
      final set = (await food.getGoal())!.changedAt;
      expect(set, isNotNull);
      await food.saveGoal(const NutritionGoal(kcal: 2900, protein: 160, carbs: 340));
      expect((await food.getGoal())!.changedAt, set, reason: 'saving the same values is no change');
      final r = await c.read(toolRegistryProvider).callTool('get_intake_targets', const {});
      expect(((jsonDecode(r.text) as Map)['targets'] as Map)['changed_at'], set!.toIso8601String());

      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.outputs.single.result.text, contains('nothing would change'));
      expect(await c.read(proposalRepoProvider).getPending(), isEmpty);

      await c.read(trainingCheckRepoProvider).markRun(DateTime(2020));
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      final p = (await c.read(proposalRepoProvider).getPending()).single;
      expect((await food.getGoal())!.kcal, 2900, reason: 'nothing is saved before approval');
      await c.read(approveProposalProvider)(p.id!);
      expect((await food.getGoal())!.kcal, 3050);
    },
  );

  test('targets count as new only when a set changes, and survive other edits', () async {
    final (c, _, _) = await setUpData(const []);
    final repo = c.read(workoutRepoProvider);
    Future<DateTime?> change(WorkoutExercise Function(WorkoutExercise) f) async {
      final Workout w = (await repo.byId(1))!;
      await repo.save(w.copyWith(name: 'Push A', exercises: [f(w.exercises.single)]));
      return (await repo.byId(1))!.exercises.single.targetsChangedAt;
    }

    expect(await change((e) => e.copyWith(targetSets: 5)), isNull);
    final at = await change((e) => e.copyWith(targetReps: 10));
    expect(at, isNotNull);
    expect(await change((e) => e.copyWith(targetSets: 4)), at);
  });

  test('a run without proposals counts for the next 7 days and is logged', () async {
    final (c, ai, last) = await setUpData([done, done]);
    final runner = c.read(trainingCheckRunnerProvider);
    await Future.wait<void>([runner.afterWorkout(last), runner.afterWorkout(last)]);
    await runner.afterWorkout(last);
    expect(ai.sent, hasLength(1));
    expect((await c.read(assistantRepoProvider).watchLog().first).first.message, '5 tokens in, 2 out');
  });

  test('a failed run is logged and tried again after the next workout', () async {
    final (c, ai, last) = await setUpData([const NetworkException('offline'), done]);
    final runner = c.read(trainingCheckRunnerProvider);
    await runner.afterWorkout(last);
    expect((await c.read(assistantRepoProvider).watchLog().first).single.ok, isFalse);
    await runner.afterWorkout(last);
    expect(ai.sent, hasLength(2));
  });

  test('the check by button postpones the automatic one', () async {
    final (c, ai, last) = await setUpData([done]);
    c.listen(askAiProvider, (_, _) {});
    await c
        .read(askAiProvider.notifier)
        .send(const AiTask(instruction: 'x', label: 'x', kind: AiTaskKind.trainingCheck));
    await c.read(trainingCheckRunnerProvider).afterWorkout(last);
    expect(ai.sent, ['x']);
  });

  group('nothing is sent', () {
    test('while it is off (the default)', () async {
      final (c, ai, last) = await setUpData(const [], auto: false);
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.sent, isEmpty);
    });

    test('with too little data', () async {
      final (c, ai, last) = await setUpData(const [], sessions: 2);
      expect(await c.read(hasTrainingDataProvider)(), isFalse);
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.sent, isEmpty);
    });

    test('when training is not shared', () async {
      final (c, ai, last) = await setUpData(const []);
      await c.read(assistantRepoProvider).savePolicy(const DataAccessPolicy().toggle(DataCategory.training));
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.sent, isEmpty);
    });

    test('while a training proposal waits; others do not matter', () async {
      final (c, ai, last) = await setUpData([done]);
      Future<void> propose(ProposalKind kind, Map<String, dynamic> payload) =>
          c.read(createProposalProvider)(kind: kind, payload: payload, origin: 'test');
      await propose(ProposalKind.bodyEntry, {
        'entries': [
          {'date': '2027-01-01', 'weight_kg': 80},
        ],
      });
      expect(
        ShouldCheckTrainingUseCase.isPartOfCheck(
          Proposal(
            kind: ProposalKind.intakeTargets,
            payload: const {},
            title: '',
            origin: '',
            createdAt: DateTime(2027),
          ),
        ),
        isTrue,
      );
      await propose(ProposalKind.exercises, {
        'exercises': [
          {'name': 'Dips'},
        ],
      });
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.sent, isEmpty);
      await c.read(rejectProposalProvider)(
        (await c.read(proposalRepoProvider).getPending()).firstWhere((p) => p.kind == ProposalKind.exercises).id!,
      );
      await c.read(trainingCheckRunnerProvider).afterWorkout(last);
      expect(ai.sent, hasLength(1));
    });
  });
}
