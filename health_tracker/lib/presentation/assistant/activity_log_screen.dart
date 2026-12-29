import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/assistant/domain/tool_call_log_entity.dart';
import '../../core/assistant/state/tool_activity_provider.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Local log of every AI request and tool call (F-AI-10).
class ActivityLogScreen extends ConsumerWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: BackLink(l10n.aiAssistant),
        right: TextLink(l10n.clear, size: 13, onTap: () => ref.read(clearToolLogProvider)()),
      ),
      children: [
        ScreenTitle(l10n.aiActivity),
        SubText(l10n.storedOnPhone),
        AsyncView(
          ref.watch(toolActivityProvider),
          builder: (list) {
            if (list.isEmpty) return EmptyState(l10n.noRequests);
            return Hairlines(
              top: 18,
              children: [
                for (final l in list)
                  ListRow(
                    title: l.tool,
                    subtitle: [
                      DateFmt.relative(l.at),
                      switch (l.kind) {
                        ToolKind.read => l10n.toolRead,
                        ToolKind.proposal => l10n.toolProposal,
                        ToolKind.system => l10n.toolRequest,
                      },
                      if (l.bytes > 0) l10n.kilobytesValue((l.bytes / 1024).fixed()),
                      if (l.message.isNotEmpty) _message(l.message),
                    ].join(' · '),
                    trailing: l.ok ? null : Tag(l10n.errorTag, tone: TagTone.warn),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// The token counts are stored in a fixed form, see `AskAiNotifier`.
  static String _message(String stored) {
    final m = RegExp(r'^(\d+) tokens in, (\d+) out$').firstMatch(stored);
    return m == null ? stored : l10n.tokensUsed(int.parse(m[1]!).grouped, int.parse(m[2]!).grouped);
  }
}
