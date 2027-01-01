import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/body/state/body_provider.dart';
import 'package:health_tracker/core/nutrition/domain/daily_summary_entity.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/state/daily_log_provider.dart';
import 'package:health_tracker/core/saved_foods/state/saved_food_provider.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/state/schedule_provider.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/sessions/state/session_history_provider.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_repo.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:health_tracker/presentation/nutrition/add_food_screen.dart';
import 'package:health_tracker/presentation/session/log_editor_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

final class _NoWorkouts implements WorkoutRepo {
  const _NoWorkouts();
  @override
  Future<List<Workout>> getAll() async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  Future<void> open(WidgetTester t, Widget screen) => pumpApp(
    t,
    screen,
    overrides: [
      assistantConfigProvider.overrideWith((ref) => Stream.value(const AssistantConfig())),
      scheduleProvider.overrideWith((ref) => Stream.value(const Schedule())),
      daySummaryProvider.overrideWith((ref, day) => DailySummary(day: day, entries: const [])),
      summariesProvider.overrideWith(
        (ref, r) => [for (final d in Days.range(r.$1, r.$2)) DailySummary(day: d, entries: const [])],
      ),
      savedFoodsProvider.overrideWith((ref) => Stream.value(const [])),
      bodyEntriesProvider.overrideWith((ref) => Stream.value(const [])),
      pendingProposalsProvider.overrideWith((ref) => Stream.value(const [])),
      sessionsInRangeProvider.overrideWith((ref, range) => Stream.value(const [])),
      runningSessionProvider.overrideWith((ref) => Stream.value(null)),
      workoutRepoProvider.overrideWithValue(const _NoWorkouts()),
    ],
  );

  testWidgets('days, weeks and months can be swiped, never past the present', (t) async {
    await open(t, const DashboardScreen());
    final today = Days.today, before = DateTime(today.year, today.month - 1);
    Future<void> swipe(double dx) async {
      await t.fling(find.byType(DashboardScreen), Offset(dx, 0), 1000);
      await t.pumpAndSettle();
    }

    String month(DateTime d) => d.year == today.year ? DateFmt.month(d) : '${DateFmt.month(d)} ${d.year}';
    String week(DateTime d) => DateFmt.range(d.weekStart, d.weekStart.addDays(6));
    for (final (tab, now, earlier) in [
      ('Day', DateFmt.dayLong(today), DateFmt.dayLong(today.addDays(-1))),
      ('Week', week(today), week(today.addDays(-7))),
      ('Month', month(today), month(before)),
    ]) {
      await t.tap(find.text(tab));
      await t.pumpAndSettle();
      await swipe(-300);
      expect(find.text(now), findsOneWidget, reason: tab);
      await swipe(300);
      expect(find.text(earlier), findsOneWidget, reason: tab);
      await t.tap(find.text('· now'));
      await t.pumpAndSettle();
      expect(find.text(now), findsOneWidget, reason: tab);
    }
  });

  testWidgets('every meal of a past day can be filled in', (t) async {
    await open(t, const DashboardScreen());
    for (var i = 0; i < 3; i++) {
      await t.fling(find.byType(DashboardScreen), const Offset(300, 0), 1000);
      await t.pumpAndSettle();
    }
    expect(find.text('Add food'), findsNWidgets(Meal.values.length));
    await t.tap(find.text('Add food').first);
    await t.pumpAndSettle();
    final screen = t.widget<AddFoodScreen>(find.byType(AddFoodScreen));
    expect((screen.day, screen.meal), (Days.today.addDays(-3), Meal.breakfast));
  });

  testWidgets('a workout is logged from the timeline, today and on a past day', (t) async {
    await open(t, const DashboardScreen());
    for (final label in ['Today', DateFmt.dayLong(Days.today.addDays(-1))]) {
      await t.ensureVisible(find.text('Log workout'));
      await t.tap(find.text('Log workout'));
      await t.pumpAndSettle();
      expect(find.byType(LogEditorScreen), findsOneWidget);
      expect(find.text(label), findsOneWidget);
      expect(t.widget<PillButton>(find.byType(PillButton)).onPressed, isNull, reason: 'nothing to save yet');
      await t.tap(find.text('✕'));
      await t.pumpAndSettle();
      await t.fling(find.byType(DashboardScreen), const Offset(300, 0), 1000);
      await t.pumpAndSettle();
    }
  });
}
