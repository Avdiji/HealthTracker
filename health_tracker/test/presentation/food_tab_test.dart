import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/config/theme.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/domain/nutrition_goal_entity.dart';
import 'package:health_tracker/core/nutrition/state/daily_log_provider.dart';
import 'package:health_tracker/core/nutrition/state/nutrition_goal_provider.dart';
import 'package:health_tracker/core/saved_foods/domain/saved_food_entity.dart';
import 'package:health_tracker/core/saved_foods/state/saved_food_provider.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/nutrition/add_food_screen.dart';
import 'package:health_tracker/presentation/nutrition/entry_screen.dart';
import 'package:health_tracker/presentation/nutrition/food_stats_screen.dart';
import 'package:health_tracker/presentation/saved_foods/saved_list_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

FoodLogEntry _food(int daysAgo, Meal meal, String name, double kcal, {double protein = 0}) => FoodLogEntry(
  day: Days.today.addDays(-daysAgo),
  loggedAt: Days.today.addDays(-daysAgo),
  meal: meal,
  name: name,
  macros: Macros(kcal: kcal, protein: protein),
);

void main() {
  Future<void> pumpStats(WidgetTester t, List<FoodLogEntry> entries) => pumpApp(
    t,
    const FoodStatsScreen(),
    overrides: [
      foodLogRangeProvider.overrideWith((ref, range) => Stream.value(entries)),
      nutritionGoalProvider.overrideWith((ref) => Stream.value(const NutritionGoal(kcal: 2000, protein: 100))),
    ],
  );

  testWidgets('shows statistics and can not log anything', (t) async {
    await pumpStats(t, [
      _food(0, Meal.lunch, 'Rice', 1500, protein: 30),
      _food(0, Meal.dinner, 'Soup', 500, protein: 10),
      _food(2, Meal.lunch, 'rice ', 3000, protein: 60),
    ]);
    expect(find.text('2,500'), findsOneWidget, reason: 'average of the two logged days');
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('2,000 – 3,000'), findsOneWidget);
    expect(find.text('2,250 · 90 %'), findsOneWidget, reason: 'lunch');
    expect(find.text('2× · 4,500 kcal'), findsOneWidget, reason: 'the same food, written differently');
    expect(find.textContaining('＋'), findsNothing);
    expect(find.text('Add food'), findsNothing);

    const c = AppColors.light;
    List<Color> colors() => t.widget<ValueBars>(find.byType(ValueBars)).colors;
    expect((colors()[27], colors().last), (c.amber, c.accent), reason: 'the colours of the month');
    expect(find.text('over'), findsOneWidget);

    await t.tap(find.bySemanticsLabel(RegExp('3,000 kcal')));
    await t.pumpAndSettle();
    expect(find.textContaining('3,000 kcal · +1,000', findRichText: true), findsOneWidget);

    Finder hero(String v) => find.descendant(of: find.byType(HeroNumber), matching: find.text(v));
    await t.tap(find.text('Protein'));
    await t.pumpAndSettle();
    expect(hero('50'), findsOneWidget);
    expect((colors()[27], colors().last), (c.under, c.under));
    expect(find.text('over'), findsNothing, reason: 'more protein than the target is fine');
    for (final range in ['1W', '3M', '1Y']) {
      await t.tap(find.text(range));
      await t.pumpAndSettle();
      expect(hero('50'), findsOneWidget, reason: range);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('a month scrolls back to its first day, and every bar is wide enough to tap', (t) async {
    await pumpStats(t, [_food(0, Meal.lunch, 'Rice', 2000), _food(29, Meal.lunch, 'Rice', 1234)]);
    final first = find.bySemanticsLabel(RegExp('1,234 kcal'));
    expect(t.getSize(first).width, greaterThanOrEqualTo(24));
    expect(first.hitTestable(), findsNothing, reason: 'starts at the newest day');
    await t.drag(find.byType(ValueBars), const Offset(600, 0));
    await t.pumpAndSettle();
    await t.tap(first);
    await t.pumpAndSettle();
    expect(find.textContaining('1,234 kcal · −766', findRichText: true), findsOneWidget);
    await t.tap(find.text('3M'));
    await t.pumpAndSettle();
    expect(find.text('One bar = average of one week'), findsOneWidget);
  });

  testWidgets('without entries it says where to log food', (t) async {
    await pumpStats(t, const []);
    expect(find.text('Nothing logged in this range. Add food in the Overview.'), findsOneWidget);
  });

  testWidgets('Saved only keeps items, it does not log them', (t) async {
    await pumpApp(
      t,
      const SavedListScreen(),
      overrides: [
        savedFoodsProvider.overrideWith(
          (ref) => Stream.value([const SavedFood(id: 1, name: 'Banana', macros: Macros(kcal: 90))]),
        ),
      ],
    );
    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Log'), findsNothing);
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
