import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/nutrition/domain/daily_summary_entity.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/domain/nutrition_usecases.dart';
import 'package:health_tracker/core/nutrition/state/daily_log_provider.dart';
import 'package:health_tracker/core/saved_foods/state/saved_food_provider.dart';
import 'package:health_tracker/l10n/date_fmt.dart';
import 'package:health_tracker/presentation/nutrition/add_food_screen.dart';
import 'package:health_tracker/presentation/nutrition/daily_log_screen.dart';
import 'package:health_tracker/presentation/nutrition/entry_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

DailySummary _emptyDay(DateTime day) => const BuildDailySummariesUseCase()(
  days: [day],
  entries: const [],
  goal: null,
  profile: null,
  body: const [],
  sessions: const [],
  activities: const [],
).first;

void main() {
  final today = DateFmt.dayLong(Days.today);
  final yesterday = DateFmt.dayLong(Days.today.addDays(-1));

  Future<void> pumpLog(WidgetTester t) => pumpApp(
    t,
    const DailyLogScreen(),
    overrides: [
      daySummaryProvider.overrideWith((ref, day) => _emptyDay(day)),
      pendingProposalsProvider.overrideWith((ref) => Stream.value(const [])),
    ],
  );

  Future<void> swipe(WidgetTester t, double dx) async {
    await t.fling(find.byType(DailyLogScreen), Offset(dx, 0), 1000);
    await t.pumpAndSettle();
  }

  testWidgets('swiping changes the day, but not past today', (t) async {
    await pumpLog(t);
    expect(find.text(today), findsOneWidget);
    expect(find.text('· now'), findsNothing);
    await swipe(t, -300);
    expect(find.text(today), findsOneWidget);
    await swipe(t, 300);
    expect(find.text(yesterday), findsOneWidget);
    await swipe(t, -300);
    expect(find.text(today), findsOneWidget);
  });

  testWidgets('"now" and a long press go back to today, a tap opens the calendar', (t) async {
    await pumpLog(t);
    await swipe(t, 300);
    await t.tap(find.text('· now'));
    await t.pumpAndSettle();
    expect(find.text(today), findsOneWidget);
    await swipe(t, 300);
    await t.longPress(find.text(yesterday));
    await t.pumpAndSettle();
    expect(find.text(today), findsOneWidget);
    await t.tap(find.text(today));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('add food has one "New entry" button, which takes over the search text', (t) async {
    await pumpApp(
      t,
      AddFoodScreen(meal: Meal.lunch, day: Days.today),
      overrides: [
        savedFoodsProvider.overrideWith((ref) => Stream.value(const [])),
        assistantAvailableProvider.overrideWithValue(false),
      ],
    );
    await t.enterText(find.byType(TextField), 'Banana');
    await t.pumpAndSettle();
    expect(find.text('New entry'), findsOneWidget);
    expect(find.textContaining('“Banana”'), findsNothing);
    await t.tap(find.text('New entry'));
    await t.pumpAndSettle();
    expect(t.widget<EntryScreen>(find.byType(EntryScreen)).draft.name, 'Banana');
    expect(find.widgetWithText(TextField, 'Banana'), findsOneWidget);
  });
}
