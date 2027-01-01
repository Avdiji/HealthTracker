import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/app.dart';
import 'package:health_tracker/config/routes.dart';
import 'package:health_tracker/core/approvals/data/proposal_committer.dart';
import 'package:health_tracker/core/approvals/data/proposal_repo_impl.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/exercises/data/exercise_repo_impl.dart';
import 'package:health_tracker/core/nutrition/data/nutrition_repo_impl.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/domain/nutrition_goal_entity.dart';
import 'package:health_tracker/core/saved_foods/data/saved_food_repo_impl.dart';
import 'package:health_tracker/core/saved_foods/domain/saved_food_entity.dart';
import 'package:health_tracker/core/schedule/data/schedule_repo_impl.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/settings/data/settings_repo_impl.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';
import 'package:health_tracker/core/settings/domain/app_settings_entity.dart';
import 'package:health_tracker/core/settings/domain/user_profile_entity.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';
import 'package:health_tracker/l10n/l10n.dart';
import 'package:health_tracker/presentation/approvals/approvals_inbox_screen.dart';
import 'package:health_tracker/presentation/approvals/proposal_review_screen.dart';
import 'package:health_tracker/presentation/assistant/activity_log_screen.dart';
import 'package:health_tracker/presentation/assistant/ai_setup_screen.dart';
import 'package:health_tracker/presentation/assistant/ask_ai_screen.dart';
import 'package:health_tracker/presentation/assistant/assistant_settings_screen.dart';
import 'package:health_tracker/presentation/exercises/exercise_detail_screen.dart';
import 'package:health_tracker/presentation/exercises/exercise_editor_screen.dart';
import 'package:health_tracker/presentation/exercises/exercise_picker_screen.dart';
import 'package:health_tracker/presentation/food_scan/ask_ai_food_screen.dart';
import 'package:health_tracker/presentation/imports/backup_screen.dart';
import 'package:health_tracker/presentation/nutrition/add_food_screen.dart';
import 'package:health_tracker/presentation/nutrition/entry_screen.dart';
import 'package:health_tracker/presentation/progress/body_screen.dart';
import 'package:health_tracker/presentation/progress/progress_screen.dart';
import 'package:health_tracker/presentation/saved_foods/saved_list_screen.dart';
import 'package:health_tracker/presentation/session/active_session_screen.dart';
import 'package:health_tracker/presentation/session/log_editor_screen.dart';
import 'package:health_tracker/presentation/session/session_summary_screen.dart';
import 'package:health_tracker/presentation/settings/app_settings_screen.dart';
import 'package:health_tracker/presentation/settings/profile_screen.dart';
import 'package:health_tracker/presentation/settings/targets_screen.dart';
import 'package:health_tracker/presentation/workouts/plan_screen.dart';
import 'package:health_tracker/presentation/workouts/workout_editor_screen.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/services/storage/secure_storage_service.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/fake_ai.dart';
import '../helpers/test_container.dart';

final _registry = Provider((ref) => ToolRegistry(ref, ref.watch(assistantRepoProvider)));

/// The whole app on a real (in-memory) database.
void main() {
  setUpAll(() async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    // The real font: the test font is much wider and would report overflows that don't exist.
    final inter = FontLoader('Inter');
    for (final w in ['Light', 'Regular', 'Medium', 'SemiBold']) {
      inter.addFont(File('assets/fonts/Inter-$w.ttf').readAsBytes().then(ByteData.sublistView));
    }
    await inter.load();
  });

  late ProviderContainer c;
  late AppDatabase db;

  Future<void> start(WidgetTester t, {Future<void> Function()? seed, Size size = const Size(360, 780)}) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (m) async => m.method == 'initialize' ? true : null,
    );
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    (c, db) = testContainer(overrides: [secureStorageProvider.overrideWithValue(FakeSecureStorage())]);
    if (seed != null) await t.runAsync(seed);
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const HealthTrackerApp()));
    await t.pumpAndSettle();
  }

  Future<void> stop(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    c.dispose();
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(db.close);
  }

  void phone(WidgetTester t, List<Locale> locales) {
    t.platformDispatcher.localesTestValue = locales;
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
  }

  for (final (locales, title) in [
    (const [Locale('de', 'AT')], 'Sprache wählen'),
    (const [Locale('en', 'US')], 'Choose your language'),
    (const [Locale('fr', 'CA')], 'Choisis ta langue'),
    (const [Locale('es', 'MX')], 'Elige tu idioma'),
    (const [Locale('it')], 'Scegli la lingua'),
    (const [Locale('pt'), Locale('de', 'CH')], 'Sprache wählen'),
    (const [Locale('pt')], 'Choose your language'),
  ]) {
    testWidgets('first start on a phone set to $locales: $title', (t) async {
      phone(t, locales);
      await start(t);
      expect(find.text(title), findsOneWidget);
      for (final name in ['English', 'Deutsch', 'Français', 'Español', 'Italiano']) {
        expect(find.text(name), findsOneWidget);
      }
      await stop(t);
    });
  }

  testWidgets('the onboarding switches at once, keeps the choice and ends in the app', (t) async {
    phone(t, const [Locale('en', 'US')]);
    await start(t);
    await t.tap(find.text('Deutsch'));
    await t.pumpAndSettle();
    expect(find.text('Sprache wählen'), findsOneWidget);
    for (final step in ['Über dich', 'Aktivität & Ziel', 'Deine Tagesziele', 'KI-Assistent']) {
      await t.tap(find.text('Weiter'));
      await t.pumpAndSettle();
      expect(find.text(step), findsOneWidget);
    }
    await t.tap(find.text('Los geht’s'));
    await t.pumpAndSettle();
    expect(find.text('Training'), findsOneWidget);
    final s = await t.runAsync(() => c.read(settingsRepoProvider).getSettings());
    expect((s!.language, s.onboarded), (AppLanguage.de, true));
    await stop(t);
  });

  testWidgets('without a tap the app keeps following the phone', (t) async {
    phone(t, const [Locale('de')]);
    await start(t);
    await t.tap(find.text('Weiter'));
    await t.pumpAndSettle();
    expect((await t.runAsync(() => c.read(settingsRepoProvider).getSettings()))!.language, isNull);
    t.platformDispatcher.localesTestValue = const [Locale('en')];
    await t.pumpAndSettle();
    expect(find.text('About you'), findsOneWidget, reason: 'the step is kept');
    await stop(t);
  });

  testWidgets('changing the language in the settings updates the open screens below', (t) async {
    phone(t, const [Locale('en')]);
    await start(t, seed: () => c.read(settingsRepoProvider).saveSettings(const AppSettings(onboarded: true)));
    await t.tap(find.text('Me'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Language'));
    await t.pumpAndSettle();
    await t.tap(find.text('Deutsch'));
    await t.pumpAndSettle();
    expect(find.text('Einstellungen'), findsOneWidget);
    await t.tap(find.text('← Ich'));
    await t.pumpAndSettle();
    expect(find.text('Körper'), findsOneWidget);
    expect(find.text('Übersicht'), findsOneWidget);
    expect(find.text('Body'), findsNothing);
    // And back to following the phone.
    await t.ensureVisible(find.text('Einstellungen'));
    await t.pumpAndSettle();
    await t.tap(find.text('Einstellungen'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sprache'));
    await t.pumpAndSettle();
    await t.tap(find.text('Auto').hitTestable().last);
    await t.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect((await t.runAsync(() => c.read(settingsRepoProvider).getSettings()))!.language, isNull);
    await stop(t);
  });

  /// Data on every screen, with names that are not English.
  Future<(List<int>, int)> seed(AppLanguage language) async {
    final settings = c.read(settingsRepoProvider), food = c.read(nutritionRepoProvider);
    final today = Days.today;
    await setUpFakeAi(c.read(assistantRepoProvider));
    await settings.saveSettings(AppSettings(onboarded: true, showFat: true, language: language));
    await settings.saveProfile(
      UserProfile(birthDate: DateTime(1990), sex: Sex.male, heightCm: 182, weightKg: 82, goal: GoalType.cut),
    );
    await food.saveGoal(const NutritionGoal(kcal: 2350, protein: 160, carbs: 240));
    for (var d = 0; d < 9; d++) {
      final day = today.addDays(-d);
      await food.addAll([
        for (final m in Meal.values)
          if (d > 0 || m.index < 2)
            FoodLogEntry(
              day: day,
              loggedAt: day.add(Duration(minutes: m.defaultMinutes)),
              meal: m,
              name: 'Haferflocken mit Beeren',
              grams: m == Meal.lunch ? null : 250,
              servings: m == Meal.lunch ? 1.5 : null,
              macros: const Macros(kcal: 1240, protein: 44, carbs: 60, fat: 14),
              source: LogSource.ai,
            ),
      ]);
      await food.addActivity(ActivityEntry(day: day, name: 'Radtour', kcal: 310));
    }
    await c
        .read(savedFoodRepoProvider)
        .save(const SavedFood(name: 'Magerquark', grams: 250, macros: Macros(kcal: 170, protein: 30)));
    final commit = c.read(proposalCommitterProvider);
    await commit.commit(
      ProposalKind.sessionLog,
      ProposalPayloads.normalize(ProposalKind.sessionLog, {
        'sessions': [
          for (var i = 0; i < 4; i++)
            {
              'name': 'Beintag',
              'started_at': today.addDays(-7 * i - 1).add(const Duration(hours: 18)).toIso8601String(),
              'exercises': [
                {
                  'name': 'Kniebeuge',
                  'sets': [
                    {'weight_kg': 107.5 - i * 5, 'reps': 5},
                    {'weight_kg': 100, 'reps': 5},
                  ],
                },
              ],
            },
        ],
      }),
    );
    await commit.commit(
      ProposalKind.bodyEntry,
      ProposalPayloads.normalize(ProposalKind.bodyEntry, {
        'entries': [
          for (var i = 0; i < 6; i++) {'date': today.addDays(-3 * i).dayKey, 'weight_kg': 82.4 + i / 5, 'waist_cm': 90},
        ],
      }),
    );
    final squat = (await c.read(exerciseRepoProvider).byName('Kniebeuge'))!;
    final workout = Workout(
      name: 'Oberkörper',
      exercises: [WorkoutExercise(exercise: squat, targetReps: 5, targetWeight: 102.5)],
    );
    await c.read(workoutRepoProvider).save(workout);
    final workoutId = (await c.read(workoutRepoProvider).byName('Oberkörper'))!.id!;
    await c.read(workoutRepoProvider).save(const Workout(name: 'Beine'));
    await c
        .read(scheduleRepoProvider)
        .saveOrder(
          WorkoutOrder(
            slots: [
              OrderSlot(workoutId: workoutId, name: 'Oberkörper'),
              const OrderSlot.rest(),
            ],
            nextDay: today.addDays(-1),
          ),
        );
    final entry = (await food.getRange(today, today)).first.id!;
    final session = (await c.read(sessionRepoProvider).getRange(today.addDays(-30), today)).first.id!;
    final proposals = <int>[];
    Future<void> propose(String tool, Map<String, dynamic> args) async {
      final r = await c.read(_registry).callTool(tool, args);
      expect(r.isError, isFalse, reason: r.text);
      proposals.add(r.proposalId!);
    }

    await propose('propose_edit', {
      'changes': [
        {
          'type': 'food_entry',
          'id': entry,
          'set': {'grams': 180, 'meal': 'dinner'},
        },
      ],
    });
    await propose('propose_workout_plan', {
      'plans': [
        {
          'type': 'weekdays',
          'name': 'Beine',
          'weekdays': ['tue', 'fri'],
        },
        {
          'type': 'order',
          'order': [
            {'name': 'Oberkörper'},
            'rest',
            {'name': 'Beine'},
          ],
        },
      ],
    });
    await propose('propose_delete', {
      'items': [
        {'type': 'exercise', 'id': squat.id},
        {'type': 'session', 'id': session},
      ],
    });
    for (final (kind, payload) in [
      (
        ProposalKind.mealLog,
        {
          'day': today.dayKey,
          'meal': 'dinner',
          'dishes': [
            {'name': 'Linsensuppe', 'kcal': 520, 'protein_g': 24, 'carbs_g': 60, 'fat_g': 14, 'grams': 400},
          ],
        },
      ),
      (ProposalKind.intakeTargets, {'kcal': 2100, 'protein_g': 170, 'carbs_g': 200, 'rationale': 'Leichtes Defizit'}),
      (
        ProposalKind.bodyEntry,
        {
          'entries': [
            {'date': today.dayKey, 'weight_kg': 82.1, 'waist_cm': 89.5},
          ],
        },
      ),
    ]) {
      final p = ProposalPayloads.normalize(kind, payload);
      final (title, summary) = ProposalPayloads.describe(kind, p);
      proposals.add(
        await c
            .read(proposalRepoProvider)
            .insert(
              Proposal(
                kind: kind,
                origin: 'test',
                title: title,
                summary: summary,
                payload: p,
                createdAt: DateTime.now(),
              ),
            ),
      );
    }
    return (proposals, session);
  }

  // Phrases of the English texts that would give away an untranslated spot; placeholders cut them into parts.
  final arb = {
    for (final l in AppLanguage.values)
      l: jsonDecode(File('lib/l10n/app_${l.name}.arb').readAsStringSync()) as Map<String, dynamic>,
  };
  Set<String> englishOnly(AppLanguage l) => {
    for (final e in arb[AppLanguage.en]!.entries)
      // Every language is listed under its own name.
      if (!e.key.startsWith('@') &&
          e.key != 'languageName' &&
          !(e.value as String).contains('{') &&
          !arb[l]!.containsValue(e.value))
        e.value as String,
  };
  final englishWords = RegExp(
    r'\b(the|and|your|with|from|today|yesterday|sets|set \d|reps|days?|week|month|exercises?|entry|entries|left|over|'
    r'Mon|Tue|Wed|Thu|Fri|Sat|Sun|Dec|Oct|May|protein|breakfast|lunch|dinner)\b',
  );

  for (final language in AppLanguage.values) {
    testWidgets('every screen in ${language.englishName}: fits a small phone, in one language', (t) async {
      late List<int> proposals;
      late int session;
      final untranslated = <String>{}, english = englishOnly(language);
      // Narrow but tall, so the lists build all of their rows.
      await start(t, size: const Size(360, 3000), seed: () async => (proposals, session) = await seed(language));

      void check(String where) {
        expect(t.takeException(), isNull, reason: where);
        if (language == AppLanguage.en) return;
        for (final w in t.widgetList<RichText>(find.byType(RichText))) {
          final text = w.text.toPlainText();
          final bad = english.contains(text) || text.split(' · ').any(english.contains) || englishWords.hasMatch(text);
          if (bad) untranslated.add('$where: "$text"');
        }
      }

      Future<void> tapAll(String where, List<String> labels) async {
        for (final l in labels) {
          await t.tap(find.text(l).hitTestable().first);
          await t.pumpAndSettle();
          check('$where → $l');
        }
      }

      check('today');
      await tapAll('today', [l10n.week, l10n.month]);
      await tapAll('tabs', [l10n.navTrain, l10n.exercises, l10n.history]);
      await tapAll('history', [l10n.metricVolume, l10n.burned]);
      await tapAll('tabs', [l10n.navFood, l10n.navMe]);

      final exercise = (await t.runAsync(() => c.read(exerciseRepoProvider).byName('Kniebeuge')))!;
      final today = Days.today;
      Future<void> visit(Widget screen, [List<String> tabs = const []]) async {
        Routes.navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen)).ignore();
        await t.pumpAndSettle();
        check('${screen.runtimeType}');
        await tapAll('${screen.runtimeType}', tabs);
        Routes.navigatorKey.currentState!.pop();
        await t.pumpAndSettle();
      }

      await visit(const ApprovalsInboxScreen());
      for (final id in proposals) {
        await visit(ProposalReviewScreen(id: id));
      }
      await visit(const ActivityLogScreen());
      await visit(const AiSetupScreen(), ['Claude', 'Ollama']);
      await visit(const AskAiScreen());
      await visit(const AssistantSettingsScreen());
      await visit(ExerciseDetailScreen(exercise: exercise), [l10n.metricVolume, l10n.all]);
      await visit(ExerciseEditorScreen(exercise: exercise));
      await visit(const ExercisePickerScreen());
      await visit(AskAiFoodScreen(meal: Meal.lunch, day: today), [l10n.nutritionLabel]);
      await visit(const BackupScreen());
      await visit(AddFoodScreen(meal: Meal.breakfast, day: today));
      await visit(
        EntryScreen(
          logTo: (Meal.breakfast, today),
          draft: const EntryDraft(name: 'Suppe', macros: Macros(kcal: 1520, protein: 10)),
        ),
      );
      await visit(const BodyScreen(), [l10n.measureWaist]);
      await visit(const ProgressScreen(), [l10n.records, l10n.energy]);
      await visit(const SavedListScreen());
      await visit(SessionSummaryScreen(id: session, justFinished: true));
      final logged = (await t.runAsync(() => c.read(sessionRepoProvider).byId(session)))!;
      await visit(LogEditorScreen.edit(logged));
      await visit(const AppSettingsScreen());
      await visit(const ProfileScreen());
      await visit(const TargetsScreen());
      final workout = (await t.runAsync(() => c.read(workoutRepoProvider).byName('Oberkörper')))!;
      for (final (title, plan) in [
        ('Beine', null),
        ('Beine', IntervalPlan(every: 3, start: today)),
        ('Oberkörper', (await t.runAsync(() => c.read(scheduleRepoProvider).get()))!.order),
      ]) {
        await visit(
          PlanScreen(
            title: title,
            plan: plan,
            workout: const OrderSlot(name: 'Beine'),
          ),
          plan == null ? [l10n.planWeekdays] : const [],
        );
      }
      await visit(WorkoutEditorScreen(workout: workout), ['Kniebeuge']);
      await t.runAsync(() => c.read(activeSessionProvider.notifier).start(workout: workout));
      await t.pumpAndSettle();
      check('running workout');
      await visit(const ActiveSessionScreen());
      expect(untranslated, isEmpty);
      await stop(t);
    });
  }
}
