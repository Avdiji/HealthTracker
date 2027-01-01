import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/state/schedule_provider.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/sessions/state/session_history_provider.dart';
import 'package:health_tracker/core/workouts/state/workout_provider.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/train/train_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<ActionBarItem> importItem(WidgetTester t, {required bool ai}) async {
    await pumpApp(
      t,
      const TrainScreen(),
      overrides: [
        assistantAvailableProvider.overrideWithValue(ai),
        runningSessionProvider.overrideWith((ref) => Stream.value(null)),
        workoutLastDoneProvider.overrideWithValue(const {}),
        workoutsProvider.overrideWith((ref) => Stream.value(const [])),
        scheduleProvider.overrideWith((ref) => Stream.value(const Schedule())),
      ],
    );
    final bar = t.widget<ActionBar>(find.byType(ActionBar));
    return bar.items.singleWhere((i) => i.label == l10n.importRoutine);
  }

  testWidgets('a routine can only be imported when AI is set up', (t) async {
    expect((await importItem(t, ai: true)).onTap, isNotNull);
    expect(find.text(l10n.noWorkoutsYet), findsOneWidget);
  });

  testWidgets('without AI the import is greyed out and the empty text does not suggest it', (t) async {
    expect((await importItem(t, ai: false)).onTap, isNull);
    expect(find.text(l10n.noWorkoutsYetNoAi), findsOneWidget);
    expect(find.text(l10n.askAi), findsNothing);
  });
}
