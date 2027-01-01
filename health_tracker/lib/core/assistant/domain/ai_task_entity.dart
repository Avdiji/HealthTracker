/// A task started from a button in the app (F-AI-08).
enum AiTaskKind { mealPhoto, mealText, nutritionLabel, import, workout, targets, routine }

/// A request to the AI: what the model is told, what the user sees, and an optional file.
final class AiTask {
  const AiTask({required this.instruction, required this.label, this.filePath, this.fileName});

  /// Built by [aiTaskInstruction], or the user's own words.
  final String instruction;

  /// Shown as the user's message.
  final String label;
  final String? filePath;
  final String? fileName;
}

/// The instruction for the model behind each button.
String aiTaskInstruction(AiTaskKind kind, [Map<String, String> p = const {}]) {
  final description = p['description'];
  final described = description == null ? '' : 'What I had, in my words: "$description". ';
  return switch (kind) {
    AiTaskKind.mealPhoto || AiTaskKind.mealText =>
      'Log this as ${p['meal'] ?? 'a meal'}${p['day'] == null ? '' : ' on ${p['day']}'}${p['time'] == null ? '' : ' at ${p['time']}'}. '
          '$described'
          '${kind == AiTaskKind.mealText ? 'There is no photo: assume usual portions where I gave no amount. ' : ''}'
          'Estimate each dish or drink with its portion and total kcal/macros, note the ingredients as text, then call '
          'propose_meal_log with one entry per dish (never per ingredient). Do not ask back; estimate.',
    AiTaskKind.nutritionLabel =>
      'Read this nutrition label and log it with propose_meal_log as one dish'
          '${p['meal'] == null ? '' : ' for ${p['meal']}'}${p['day'] == null ? '' : ' on ${p['day']}'}'
          '${p['time'] == null ? '' : ' at ${p['time']}'}. Use the amount of one serving from the label and give '
          'totals for that amount.${description == null ? '' : ' My note, which wins over the serving size: "$description".'}',
    AiTaskKind.import =>
      'Import this ${p['kind'] ?? 'file'}. Match exercises with the read tools, propose missing ones, then call the '
          'matching propose_* tool. Food goes in as eaten dishes with propose_meal_log, one entry per dish.',
    AiTaskKind.workout =>
      'Create workouts for me: ${p['request'] ?? ''}. Read my profile, list_exercises and list_workouts first, then '
          'call propose_workout once per workout. If I said when I want to train, also call propose_workout_plan.',
    AiTaskKind.routine =>
      'Import the workout routine in this file. Read list_exercises first and reuse matching exercises; every other '
          'exercise in the file becomes a new one. Keep the sets, reps and weights as written (skip rest '
          'times). Call propose_workout once per workout or training day in the file. If the file says on which days or in '
          'which order to train, call propose_workout_plan once afterwards.',
    AiTaskKind.targets =>
      'Suggest daily calorie and protein targets for me. Read get_profile and get_intake_targets, explain briefly, '
          'then call propose_intake_targets.',
  };
}
