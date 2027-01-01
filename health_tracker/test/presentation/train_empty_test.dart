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
  Future<void> pumpTrain(WidgetTester t, {required bool ai}) => pumpApp(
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

  testWidgets('with AI the empty Train tab suggests asking it', (t) async {
    await pumpTrain(t, ai: true);
    expect(find.text(l10n.noWorkoutsYet), findsOneWidget);
    expect(find.text(l10n.askAi), findsOneWidget);
  });

  testWidgets('without AI the empty Train tab does not mention it', (t) async {
    await pumpTrain(t, ai: false);
    expect(find.text(l10n.noWorkoutsYetNoAi), findsOneWidget);
    expect(find.text(l10n.askAi), findsNothing);
  });
}
