import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants.dart';
import '../../../../services/android/app_info.dart';
import '../../domain/data_access_policy_entity.dart';
import '../../domain/tool_call_log_entity.dart';
import '../assistant_repo_impl.dart';
import 'mcp_tool.dart';

/// Explains the data model and the approval rule to Claude (MCP `instructions`).
const serverInstructions = '''
HealthTracker is the user's private fitness & nutrition tracker on their Android phone. All data lives on the phone.

Rules:
- You can only READ data and PROPOSE changes. Every propose_* call creates a pending proposal that the user reviews,
  may edit, and approves or rejects in the app. Nothing is saved before approval. Tell the user to check the app.
- Before proposing, check list_pending_proposals to avoid duplicates, and match existing items:
  exercises via list_exercises (exercise_id) and workouts via list_workouts.
- If the user's message contains a hand-off id like "H-a1b2c3", pass it as handoff_id.
- Read tools may answer "not shared" when the user disabled that category; respect that and do not ask again.

Units: weight in kg, lengths in cm, energy in kcal, macros in grams, dates YYYY-MM-DD in the user's local time.
Meals: breakfast, lunch, dinner, snack. Food is logged per dish: one entry per dish or drink with totals for the
portion, ingredients only as a text note. There is no food or recipe library to read or add to.
Workouts have no schedule, durations or rest times.
Exercise tracking types: repsWeight (reps × kg), reps, time (seconds), distance (km).
''';

List<McpTool> systemTools(Ref ref) => [
  McpTool(
    name: 'ping',
    title: 'Check connection',
    description: 'Connection test. Returns the app version and which data categories the user shares.',
    kind: ToolKind.system,
    run: (_) async {
      final policy = await ref.read(assistantRepoProvider).getPolicy();
      return {
        'ok': true,
        'app': AppConstants.appName,
        'version': AppInfo.version,
        'shared_categories': [
          for (final c in DataCategory.values)
            if (policy.allows(c)) c.name,
        ],
        'proposals_enabled': policy.proposalsEnabled,
        'phone_time': DateTime.now().toIso8601String(),
      };
    },
  ),
];
