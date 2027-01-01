import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/domain/ai_provider_entity.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/assistant/state/data_access_provider.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/exercises/domain/exercise_repo.dart';
import 'package:health_tracker/core/nutrition/domain/daily_summary_entity.dart';
import 'package:health_tracker/core/nutrition/state/daily_log_provider.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/state/schedule_provider.dart';
import 'package:health_tracker/core/sessions/domain/session_repo.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/sessions/state/session_history_provider.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';
import 'package:health_tracker/core/training_check/data/training_check_repo_impl.dart';
import 'package:health_tracker/core/training_check/domain/training_check_entity.dart';
import 'package:health_tracker/core/training_check/domain/training_check_repo.dart';
import 'package:health_tracker/core/training_check/domain/training_check_usecases.dart';
import 'package:health_tracker/core/training_check/state/training_check_provider.dart';
import 'package:health_tracker/presentation/assistant/ask_ai_screen.dart';
import 'package:health_tracker/presentation/assistant/assistant_settings_screen.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/dashboard/widgets/day_view.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

final class _Checks implements TrainingCheckRepo {
  final saved = <bool>[];
  @override
  Stream<TrainingCheck> watch() => Stream.value(const TrainingCheck());
  @override
  Future<TrainingCheck> get() async => const TrainingCheck();
  @override
  Future<void> setAuto(bool auto) async => saved.add(auto);
  @override
  Future<void> markRun(DateTime at) async {}
}

final class _Sessions implements SessionRepo {
  const _Sessions(this.count);
  final int count;
  @override
  Future<Map<int, int>> sessionCounts() async => {1: count};
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final class _Exercises implements ExerciseRepo {
  const _Exercises();
  @override
  Future<List<Exercise>> getAll() async => const [Exercise(id: 1, name: 'Bench'), Exercise(id: 2, name: 'Curl')];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final class _FakeAsk extends AskAiNotifier {
  static final sent = <AiTask>[];
  @override
  Future<List<int>> send(AiTask task) async {
    sent.add(task);
    return const [];
  }
}

void main() {
  const cfg = AssistantConfig(provider: AiProvider.claude, models: {AiProvider.claude: 'm'});
  final ai = assistantConfigProvider.overrideWith((ref) => Stream.value(cfg));

  Future<void> today(
    WidgetTester t, {
    required bool enough,
    bool aiOn = true,
    int daysAgo = 0,
    AppLanguage language = AppLanguage.en,
  }) => pumpApp(
    t,
    DayView(day: Days.today.addDays(-daysAgo)),
    language: language,
    overrides: <Override>[
      aiOn ? ai : assistantConfigProvider.overrideWith((ref) => Stream.value(const AssistantConfig())),
      hasTrainingDataProvider.overrideWithValue(HasTrainingDataUseCase(_Sessions(enough ? 3 : 2))),
      trainingCheckParamsProvider.overrideWithValue(const TrainingCheckParamsUseCase(_Sessions(3), _Exercises())),
      askAiProvider.overrideWith(_FakeAsk.new),
      scheduleProvider.overrideWith((ref) => Stream.value(const Schedule())),
      daySummaryProvider.overrideWith((ref, day) => DailySummary(day: day, entries: const [])),
      pendingProposalsProvider.overrideWith((ref) => Stream.value(const [])),
      sessionsInRangeProvider.overrideWith((ref, range) => Stream.value(const [])),
      runningSessionProvider.overrideWith((ref) => Stream.value(null)),
    ],
  );

  setUp(_FakeAsk.sent.clear);

  testWidgets('the button asks the AI', (t) async {
    await today(t, enough: true);
    await t.tap(find.text('Check progress'));
    await t.pumpAndSettle();
    expect(find.byType(AskAiScreen), findsOneWidget);
    expect(_FakeAsk.sent.single.kind, AiTaskKind.trainingCheck);
    expect(_FakeAsk.sent.single.instruction, contains('enough data: Bench (id 1). Go'));
  });

  for (final l in AppLanguage.values) {
    testWidgets('the actions fit on a small phone in ${l.englishName}', (t) async {
      await today(t, enough: true, language: l);
      t.view.physicalSize = const Size(360, 740);
      await t.pumpAndSettle();
      expect(find.text(l10n.checkTraining), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('with too little data it says so and sends nothing', (t) async {
    await today(t, enough: false);
    await t.tap(find.text('Check progress'));
    await t.pumpAndSettle();
    expect(find.text(l10n.checkTrainingTooEarly(3)), findsOneWidget);
    expect(_FakeAsk.sent, isEmpty);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('no button without AI', (t) async {
    await today(t, enough: true, aiOn: false);
    expect(find.text('Check progress'), findsNothing);
  });

  testWidgets('only on today, not on other days', (t) async {
    await today(t, enough: true, daysAgo: 1);
    expect(find.text('Ask AI'), findsOneWidget);
    expect(find.text('Check progress'), findsNothing);
  });

  for (final shared in [true, false]) {
    testWidgets('the automatic check ${shared ? 'is off until switched on' : 'is not offered without training data'}', (
      t,
    ) async {
      final checks = _Checks();
      await pumpApp(
        t,
        const AssistantSettingsScreen(),
        overrides: [
          ai,
          dataAccessPolicyProvider.overrideWith(
            (ref) => Stream.value(
              shared ? const DataAccessPolicy() : const DataAccessPolicy().toggle(DataCategory.training),
            ),
          ),
          trainingCheckRepoProvider.overrideWithValue(checks),
        ],
      );
      final row = find.widgetWithText(SwitchRow, 'Check training automatically', skipOffstage: false);
      await t.scrollUntilVisible(find.text(l10n.aiActivity), 200, scrollable: find.byType(Scrollable).first);
      expect(row, shared ? findsOneWidget : findsNothing);
      if (!shared) return;
      final s = t.widget<SwitchRow>(row);
      expect(s.value, isFalse);
      s.onChanged(true);
      expect(checks.saved, [true]);
    });
  }
}
