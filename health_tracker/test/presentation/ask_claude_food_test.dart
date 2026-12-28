import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/data/handoff/handoff_instruction_builder.dart';
import 'package:health_tracker/core/assistant/domain/handoff_entity.dart';
import 'package:health_tracker/core/assistant/state/assistant_connection_provider.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/food_scan/ask_claude_food_screen.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_container.dart';

void main() {
  const builder = HandoffInstructionBuilderImpl();

  testWidgets('a description alone is enough to ask Claude', (t) async {
    final (c, db) = testContainer();
    final sent = <Map<Object?, Object?>>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('app.healthtracker/handoff'), (
      call,
    ) async {
      sent.add(call.arguments as Map<Object?, Object?>);
      return 'ok';
    });
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);

    await pumpApp(
      t,
      AskClaudeFoodScreen(meal: Meal.lunch, day: Days.today),
      overrides: [appDatabaseProvider.overrideWithValue(db), assistantAvailableProvider.overrideWithValue(true)],
    );
    PillButton send() => t.widget(find.widgetWithText(PillButton, 'Send to Claude'));
    expect(send().onPressed, isNull, reason: 'nothing to send yet');

    await t.enterText(find.byType(TextField), '2 eggs and toast');
    await t.pump();
    await t.runAsync(() async {
      send().onPressed!();
      while (sent.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    expect(sent.single['path'], isNull);
    expect(sent.single['text'], allOf(contains('2 eggs and toast'), contains('lunch'), contains('propose_meal_log')));

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
    await t.runAsync(() => disposeAll(c, db));
  });

  testWidgets('a nutrition label still needs its photo', (t) async {
    await pumpApp(t, AskClaudeFoodScreen(meal: Meal.lunch, day: Days.today, initialText: 'half the pack'));
    PillButton send() => t.widget(find.widgetWithText(PillButton, 'Send to Claude'));
    expect(send().onPressed, isNotNull);
    await t.tap(find.text('Nutrition label'));
    await t.pump();
    expect(send().onPressed, isNull);
  });

  test('the instruction carries the description, with and without a photo', () {
    const p = {'meal': 'lunch', 'description': 'a latte'};
    expect(
      builder.build(HandoffKind.mealText, 'H-1', p),
      allOf(contains('"a latte"'), contains('no photo'), contains('H-1')),
    );
    final photo = builder.build(HandoffKind.mealPhoto, 'H-1', p);
    expect(photo, contains('"a latte"'));
    expect(photo, isNot(contains('no photo')));
    expect(builder.build(HandoffKind.mealPhoto, 'H-1', const {'meal': 'lunch'}), isNot(contains('my words')));
    expect(builder.build(HandoffKind.nutritionLabel, 'H-1', p), contains('"a latte"'));
  });
}
