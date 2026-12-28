import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/assistant/domain/handoff_entity.dart';
import '../../../core/assistant/state/assistant_connection_provider.dart';
import '../../../core/assistant/state/setup_wizard_provider.dart';
import '../../../services/android/handoff_intent_service.dart';
import '../../../utils/exceptions/exception_mapper.dart';
import '../../assistant/setup_wizard_screen.dart';
import 'layout.dart';

/// Shows [child] only when Claude is set up and enabled (AI is optional and off by default).
class AssistantGate extends ConsumerWidget {
  const AssistantGate({super.key, required this.child, this.fallback});
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(assistantAvailableProvider) ? child : (fallback ?? const SizedBox.shrink());
}

/// Hands an instruction, with or without a file, to the Claude app (F-AI-08). The result returns as a proposal.
/// Resolves to true when Claude was opened.
Future<bool> askClaude(
  BuildContext context,
  WidgetRef ref,
  HandoffKind kind, {
  String? filePath,
  String? mimeType,
  Map<String, String> params = const {},
}) async {
  if (!ref.read(assistantAvailableProvider)) {
    await Routes.push(context, const SetupWizardScreen());
    return false;
  }
  try {
    final h = await ref.read(createHandoffProvider)(kind, filePath: filePath, params: params);
    final r = await ref
        .read(handoffIntentServiceProvider)
        .share(instruction: h.instruction, filePath: filePath, mimeType: mimeType);
    if (context.mounted) {
      context.toast(switch (r.status) {
        HandoffStatus.sent =>
          filePath == null
              ? 'Opened Claude. If the prompt is empty, paste – the result shows up here for review.'
              : 'File attached in Claude. Long-press the prompt box and paste the instruction.',
        HandoffStatus.notInstalled => 'The Claude app isn\'t installed. Install it from the Play Store.',
        HandoffStatus.unsupported => 'Claude doesn\'t accept this file type (${r.detail}).',
        HandoffStatus.failed => 'Couldn\'t open Claude: ${r.detail}',
      });
    }
    return r.status == HandoffStatus.sent;
  } catch (e) {
    if (context.mounted) context.toast(ExceptionMapper.message(e));
    return false;
  }
}

/// Text link "Ask Claude →", hidden when Claude is off.
class AskClaudeLink extends ConsumerWidget {
  const AskClaudeLink({super.key, required this.onTap, this.label = 'Ask Claude →'});
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AssistantGate(child: TextLink(label, size: 13, onTap: onTap));
}

/// Small "from Claude" marker.
class AssistantBadge extends StatelessWidget {
  const AssistantBadge({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('from Claude', style: AppText.tiny(context.c).copyWith(color: context.c.warn));
}
