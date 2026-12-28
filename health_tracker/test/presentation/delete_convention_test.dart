import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/config/theme.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/state/daily_log_provider.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/state/workout_provider.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/train/activity_sheet.dart';
import 'package:health_tracker/presentation/workouts/workout_editor_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('a list row deletes through its bin, and only after confirming', (t) async {
    final deleted = <int>[];
    await pumpApp(
      t,
      Builder(builder: (context) => TextLink('open', onTap: () => showActivitySheet(context))),
      overrides: [
        activitiesRangeProvider.overrideWith(
          (ref, r) => Stream.value([ActivityEntry(id: 7, day: Days.today, name: 'Walk', kcal: 180)]),
        ),
        nutritionDeleteActivity.overrideWithValue((id) async => deleted.add(id)),
      ],
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    Future<void> openConfirm() async {
      expect(t.widget<Icon>(find.byIcon(CupertinoIcons.trash)).color, AppColors.light.warn);
      await t.tap(find.byTooltip('Delete Walk'));
      await t.pumpAndSettle();
      expect(find.text('Delete Walk?'), findsOneWidget);
    }

    await openConfirm();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(deleted, isEmpty);

    await openConfirm();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(deleted, [7]);
  });

  testWidgets('a detail screen deletes through the bin in its top row', (t) async {
    const w = Workout(id: 1, name: 'Push day');
    await pumpApp(
      t,
      const WorkoutEditorScreen(workout: w),
      overrides: [
        workoutsProvider.overrideWith((ref) => Stream.value([w])),
      ],
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Delete workout'));
    await t.pumpAndSettle();
    expect(find.text('Delete Push day?'), findsOneWidget);
  });
}
