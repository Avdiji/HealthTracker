import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/assistant_usecases.dart';
import '../../domain/handoff_entity.dart';

/// Short, prefilled instructions for the Claude app. The hand-off id links the proposal back to the file.
final class HandoffInstructionBuilderImpl implements HandoffInstructionBuilder {
  const HandoffInstructionBuilderImpl();

  @override
  String build(HandoffKind kind, String id, Map<String, String> p) {
    final tail = 'Use the HealthTracker connector and pass handoff_id "$id".';
    final description = p['description'];
    final described = description == null ? '' : 'What I had, in my words: "$description". ';
    return switch (kind) {
      HandoffKind.mealPhoto || HandoffKind.mealText =>
        'Log this as ${p['meal'] ?? 'a meal'}${p['day'] == null ? '' : ' on ${p['day']}'}${p['time'] == null ? '' : ' at ${p['time']}'} in HealthTracker. '
            '$described'
            '${kind == HandoffKind.mealText ? 'There is no photo: assume usual portions where I gave no amount. ' : ''}'
            'Estimate each dish or drink with its portion and total kcal/macros, note the ingredients as text, then call '
            'propose_meal_log with one entry per dish (never per ingredient). $tail',
      HandoffKind.nutritionLabel =>
        'Read this nutrition label and log it in HealthTracker with propose_meal_log as one dish. '
            'Use the amount ${p['grams'] == null ? 'of one serving from the label' : '${p['grams']} g'} and give totals '
            'for that amount${p['meal'] == null ? '' : ' as ${p['meal']}'}. '
            '${description == null ? '' : 'My note, which wins over the serving size: "$description". '}$tail',
      HandoffKind.import =>
        'Import this ${p['kind'] ?? 'file'} into HealthTracker. Match exercises with the read tools, '
            'propose missing ones, then call the matching propose_* tool. Food goes in as eaten dishes with '
            'propose_meal_log, one entry per dish. $tail',
      HandoffKind.workout =>
        'Create workouts for me in HealthTracker: ${p['request'] ?? ''}. Read my profile, list_exercises and '
            'list_workouts first, then call propose_workout once per workout. $tail',
      HandoffKind.routine =>
        'Import the workout routine in this file into HealthTracker. Read list_exercises first and reuse matching '
            'exercises; every other exercise in the file becomes a new one. Keep the sets, reps and weights as '
            'written (the app has no schedule, so skip weekdays and rest times). Call propose_workout once per '
            'workout or training day in the file. $tail',
      HandoffKind.targets =>
        'Suggest daily calorie and protein targets for me. Read get_profile and get_intake_targets in HealthTracker, '
            'explain briefly, then call propose_intake_targets. $tail',
    };
  }
}

final handoffInstructionBuilderProvider = Provider<HandoffInstructionBuilder>(
  (ref) => const HandoffInstructionBuilderImpl(),
);
