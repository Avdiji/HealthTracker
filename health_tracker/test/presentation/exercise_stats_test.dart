import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/exercises/state/exercise_provider.dart';
import 'package:health_tracker/core/progress/state/progress_provider.dart';
import 'package:health_tracker/core/sessions/domain/session_repo.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/settings/state/settings_provider.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/exercises/exercise_detail_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';
import 'package:health_tracker/utils/formatters/units.dart';

import '../helpers/pump_app.dart';

void main() {
  DatedSet set(int ago, TrackingType type, {double? kg, int? reps}) => DatedSet(
    SetLog(
      exerciseId: 1,
      exerciseName: 'Bench press',
      trackingType: type,
      exerciseOrder: 0,
      setIndex: 0,
      weight: kg,
      reps: reps,
    ),
    Days.today.addDays(-ago),
    ago,
    'Push',
  );

  Future<void> pump(WidgetTester t, TrackingType type, List<DatedSet> sets) async {
    final e = Exercise(id: 1, name: 'Bench press', trackingType: type);
    await pumpApp(
      t,
      ExerciseDetailScreen(exercise: e),
      overrides: [
        exercisesProvider.overrideWith((ref) => Stream.value([e])),
        exerciseSetsProvider.overrideWith((ref, id) => sets),
        runningSessionProvider.overrideWith((ref) => Stream.value(null)),
        unitsProvider.overrideWithValue(const Units()),
      ],
    );
  }

  Finder row(String title, String value) =>
      find.byWidgetPredicate((w) => w is ListRow && w.title == title && w.trailingText == value, skipOffstage: false);

  testWidgets('weights: records of all time stay when the range changes, e1RM is gone', (t) async {
    const type = TrackingType.repsWeight;
    await pump(t, type, [
      set(200, type, kg: 100, reps: 5),
      set(200, type, kg: 60, reps: 20),
      set(3, type, kg: 90, reps: 8),
    ]);
    for (final range in ['3M', '1Y', '1W']) {
      await t.ensureVisible(find.text(range));
      await t.pumpAndSettle();
      await t.tap(find.text(range));
      await t.pumpAndSettle();
      expect(row('Best set', '100 kg × 5'), findsOneWidget);
      expect(row('Max reps', '60 kg × 20'), findsOneWidget);
      expect(row('Best volume in one workout', '1,700 kg'), findsOneWidget);
      expect(row('8+ reps', '90 kg × 8'), findsOneWidget);
    }
    expect(find.textContaining('e1RM', skipOffstage: false), findsNothing);
    await t.ensureVisible(find.text('Reps'));
    await t.pumpAndSettle();
    await t.tap(find.text('Reps'));
    await t.pumpAndSettle();
    expect(find.textContaining('Reps · last session', findRichText: true, skipOffstage: false), findsOneWidget);
  });

  testWidgets('a long chart scrolls, starting at the newest workout; a short one does not', (t) async {
    const type = TrackingType.repsWeight;
    Finder chart() => find.descendant(of: find.byType(ThinLineChart), matching: find.byType(Scrollable));
    await pump(t, type, [for (var i = 60; i >= 1; i--) set(i, type, kg: 50.0 + 60 - i, reps: 5)]);
    final newest = DateFmt.dayMonth(Days.today.addDays(-1));
    final position = t.state<ScrollableState>(chart()).position;
    expect(position.maxScrollExtent, greaterThan(500));
    expect(t.getRect(find.textContaining(newest).first).right, lessThanOrEqualTo(412));
    await t.drag(chart(), const Offset(3000, 0));
    await t.pumpAndSettle();
    expect(position.pixels, position.maxScrollExtent);

    await t.tap(find.text('1W'));
    await t.pumpAndSettle();
    expect(chart(), findsNothing);
  });

  testWidgets('reps only: no weights anywhere', (t) async {
    const type = TrackingType.reps;
    await pump(t, type, [set(5, type, reps: 12), set(2, type, reps: 10), set(2, type, reps: 9)]);
    expect(row('Max reps', '12 reps'), findsOneWidget);
    expect(row('Most in one workout', '19 reps'), findsOneWidget);
    expect(find.text('Best set', skipOffstage: false), findsNothing);
    expect(find.text('Volume', skipOffstage: false), findsNothing);
  });
}
