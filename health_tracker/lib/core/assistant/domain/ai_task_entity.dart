/// A task started from a button in the app (F-AI-08).
enum AiTaskKind { mealPhoto, mealText, nutritionLabel, import, workout, targets, routine, trainingCheck }

/// A request to the AI: what the model is told, what the user sees, and an optional file.
final class AiTask {
  const AiTask({required this.instruction, required this.label, this.kind, this.filePath, this.fileName});

  /// Built by [aiTaskInstruction], or the user's own words.
  final String instruction;

  /// Shown as the user's message.
  final String label;

  /// The button behind it; null for the user's own words.
  final AiTaskKind? kind;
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
    AiTaskKind.trainingCheck =>
      'Check how my training is going, exercise by exercise, and whether my intake targets still fit. Propose a '
          'change for everything that needs one. '
          'Exercises with enough data: ${p['exercises'] ?? 'those with at least 3 logged sessions'}. Go through all of them '
          'one by one and skip none; leave every other exercise as it is. Read get_profile, get_intake_targets, list_workouts, '
          'list_pending_proposals, list_sessions and get_body_entries for the last 8 weeks (the sessions have every set; '
          'use get_progress only when that is not enough), and get_energy_balance for the last 4 weeks. '
          'Judge by what I really lifted, not by the targets alone. '
          'All target sets and reps reached in the last 2 sessions or more: a small step up (about 2.5 - 5 % weight, '
          'or 1 - 2 reps, one set, a little more time or distance; never several at once). Stalled or getting worse over 3 '
          'sessions or more: lower the load, or swap the exercise. Otherwise, or when it was not done in these 8 weeks, '
          'or when it has "new_target" (not trained with it yet): no change. '
          'An exercise in several workouts is judged for each of them. '
          'Weigh in my age, goal, body weight trend, energy balance and protein. Losing weight or eating clearly too '
          'little: keeping the strength is a success, so take the smallest steps and do not add sets. When '
          'exercises stall then, name the likely cause instead of only lowering the load. Gaining on purpose with enough '
          'protein: normal steps. For bodyweight exercises my own weight is part of the load. Days without food entries '
          'were not logged, they are not fasting days, and today is not over yet. '
          'When something is not shared or missing, go on without it and '
          'guess nothing. '
          'Look at my plan too (weekdays, intervals, or the order with its rest days) and at what I really did: how often '
          'each muscle group is trained, whether it gets enough rest before the next time, and planned workouts I missed. '
          'When a stall comes from missed workouts or too little rest, say so and keep the targets instead of lowering '
          'them. After a break of 2 weeks or more, do not step up. Without a plan, go by the days I trained. '
          'Then re-evaluate my daily kcal and protein targets: compare how my body weight really moved with my goal and '
          'its rate, and with what I ate, how much I train (volume, intensity, workouts per week) and how the exercises '
          'develop. Real weight change counts more than any formula. '
          'Judge food by weekly averages, because the target is the same on training and rest days: a single day far above '
          'the others (a cheat day) counts into its week but is no reason for a change by itself, and neither is the '
          'weight on the days right after it. '
          'Too far off: one step of about 100 - 250 kcal in the '
          'right direction, protein to fit my body weight and goal, never below my BMR; call propose_intake_targets with '
          'carbs_g when I have a carbs target, and the reason in "rationale". Keep the targets when they were changed in '
          'the last 14 days (changed_at), when there are fewer than 3 weigh-ins over at least 2 weeks or fewer than 10 days '
          'with food entries in the last 4 weeks, or when I simply do not eat what they say (tell me that instead). '
          'Put all training changes into one propose_edit call, with only the workouts where a target or exercise really changes: '
          'give every exercise that stays with its exercise_id and its current targets, and in "rationale" one short '
          'reason per changed exercise, with body weight or food where they mattered. '
          'Propose a new workout (propose_workout, reason in "notes") only when the data '
          'clearly shows that something is missing, never as an extra. If nothing needs to change, call no propose tool at '
          'all and say so. Never propose what is already pending, and do not change my plan or delete anything; a hint about the plan belongs in the answer. Do not '
          'ask back. Answer with one short line per exercise, also for those that stay as they are, and one for the intake targets.',
    AiTaskKind.targets =>
      'Suggest daily calorie and protein targets for me. Read get_profile and get_intake_targets, explain briefly, '
          'then call propose_intake_targets.',
  };
}
