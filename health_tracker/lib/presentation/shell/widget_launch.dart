import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/assistant/data/assistant_repo_impl.dart';
import '../../core/exercises/data/exercise_repo_impl.dart';
import '../../core/home_widgets/domain/home_widget_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/schedule/data/schedule_repo_impl.dart';
import '../../core/settings/data/settings_repo_impl.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/iterable_ext.dart';
import '../dashboard/dashboard_screen.dart';
import '../exercises/exercise_detail_screen.dart';
import '../food_scan/ask_ai_food_screen.dart';
import '../food_scan/barcode_scan_screen.dart';
import '../nutrition/entry_screen.dart';
import '../progress/body_screen.dart';
import '../progress/progress_screen.dart';
import '../session/active_session_screen.dart';
import '../train/train_screen.dart';
import '../workouts/planned_actions.dart';
import 'home_shell.dart';

/// Opens what was tapped on a home-screen widget: `htwidget://open/<where>?…` (F-HW-*). Before the onboarding is done
/// it only opens the app.
Future<void> openFromWidget(WidgetRef ref, Uri uri) async {
  if (uri.host != 'open' || !(await ref.read(settingsRepoProvider).getSettings()).onboarded) return;
  // At a cold start the first screen is not there yet.
  for (var i = 0; i < 50 && !(Routes.navigatorKey.currentState?.mounted ?? false); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
  final q = uri.queryParameters;
  final meal = Meal.values.asNameMap()[q['meal']] ?? Meal.forTime(DateTime.now());
  Future<void> ai(AskAiFoodStart start) async {
    // Set up when the widget was drawn, but maybe not any more.
    if ((await ref.read(assistantRepoProvider).getConfig()).isReady) {
      await _open(
        ref,
        tab: 2,
        screen: AskAiFoodScreen(meal: meal, day: Days.today, start: start),
      );
    } else {
      await _open(ref, tab: 2);
    }
  }

  switch (uri.pathSegments.firstOrNull) {
    case 'entry':
      await _open(ref, tab: 2, screen: EntryScreen(logTo: (meal, Days.today)));
    case 'barcode':
      await _open(ref, tab: 2, screen: BarcodeScanScreen(logTo: (meal, Days.today)));
    case 'ai':
      await ai(AskAiFoodStart.text);
    case 'dictate':
      await ai(AskAiFoodStart.dictation);
    case 'photo':
      await ai(AskAiFoodStart.camera);
    case 'food':
      await _open(ref, tab: 2);
    case 'session':
      await _open(ref, tab: 1, screen: const ActiveSessionScreen());
    case 'train':
      ref.read(trainTabProvider.notifier).show(TrainTab.workouts);
      await _open(ref, tab: 1);
    case 'muscles':
      ref.read(trainTabProvider.notifier).show(TrainTab.exercises);
      await _open(ref, tab: 1);
    case 'month':
      ref.read(periodProvider.notifier).show(Period.month);
      await _open(ref, tab: 0);
    case 'move':
      await _open(ref, tab: 0);
      final p = (await ref.read(scheduleRepoProvider).get()).focus(Days.today);
      final context = Routes.navigatorKey.currentContext;
      if (p == null || '${p.workoutId}' != q['workout'] || context == null || !context.mounted) return;
      await movePlanned(context, ref, p);
    case 'stat':
      await _stat(ref, q['key'] ?? '');
    default:
      await _open(ref, tab: 0);
  }
}

Future<void> _stat(WidgetRef ref, String key) async {
  final id = StatKey.exerciseId(key);
  if (id != null) {
    final e = await ref.read(exerciseRepoProvider).byId(id);
    return _open(ref, tab: 3, screen: e == null ? const ProgressScreen() : ExerciseDetailScreen(exercise: e));
  }
  switch (key) {
    case StatKey.weight:
      await _open(ref, tab: 3, screen: const BodyScreen());
    case StatKey.workouts:
      ref.read(trainTabProvider.notifier).show(TrainTab.history);
      await _open(ref, tab: 1);
    case StatKey.records:
      await _open(ref, tab: 3, screen: const ProgressScreen(tab: ProgressTab.records));
    default:
      await _open(ref, tab: 3, screen: const ProgressScreen(tab: ProgressTab.energy));
  }
}

/// Goes back to the tabs first, so Back never leads to an older screen. A form with typed text asks through its own
/// `PopScope`; then it stays open.
Future<void> _open(WidgetRef ref, {required int tab, Widget? screen}) async {
  Routes.navigatorKey.currentState?.popUntil((r) => r.isFirst);
  ref.read(homeTabProvider.notifier).go(tab);
  if (screen != null) Routes.open(screen).ignore();
}
