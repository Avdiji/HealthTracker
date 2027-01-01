import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../core/assistant/domain/ai_task_entity.dart';
import '../../../core/assistant/state/assistant_provider.dart';
import '../../../l10n/l10n.dart';
import '../../assistant/ai_setup_screen.dart';
import '../../assistant/ask_ai_screen.dart';
import 'layout.dart';

/// Runs a task with the user's AI and shows the result for review (F-AI-08). Offers the setup first when AI is off.
/// [label] is what the user sees as their request. With [replace] the current screen is left.
Future<void> askAi(
  BuildContext context,
  WidgetRef ref,
  AiTaskKind kind, {
  required String label,
  String? filePath,
  String? fileName,
  Map<String, String> params = const {},
  bool replace = false,
}) async {
  if (!ref.read(assistantAvailableProvider)) {
    final done = await Routes.push<bool>(context, const AiSetupScreen());
    if (done != true || !context.mounted) return;
  }
  final screen = AskAiScreen(
    task: AiTask(
      kind: kind,
      instruction: aiTaskInstruction(kind, params),
      label: label,
      filePath: filePath,
      fileName: fileName,
    ),
  );
  await (replace ? Routes.replace<void>(context, screen) : Routes.push<void>(context, screen));
}

/// Text link "Ask AI →", hidden when AI is off.
class AskAiLink extends ConsumerWidget {
  const AskAiLink({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(assistantAvailableProvider)
      ? TextLink(l10n.askAiArrow, size: 13, onTap: onTap)
      : const SizedBox.shrink();
}
