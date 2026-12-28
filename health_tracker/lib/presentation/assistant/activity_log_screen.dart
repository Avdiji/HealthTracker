import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/assistant/domain/tool_call_log_entity.dart';
import '../../core/assistant/state/tool_activity_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';

/// Local log of every AI request and tool call (F-AI-10).
class ActivityLogScreen extends ConsumerWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const BackLink('AI assistant'),
        right: TextLink('Clear', size: 13, onTap: () => ref.read(clearToolLogProvider)()),
      ),
      children: [
        const ScreenTitle('Activity'),
        const SubText('Stored on this phone only.'),
        AsyncView(
          ref.watch(toolActivityProvider),
          builder: (list) {
            if (list.isEmpty) return const EmptyState('No requests yet.');
            return Hairlines(
              top: 18,
              children: [
                for (final l in list)
                  ListRow(
                    title: l.tool,
                    subtitle: [
                      '${DateFmt.relativeDays(l.at)} ${DateFmt.time(l.at)}',
                      switch (l.kind) {
                        ToolKind.read => 'read',
                        ToolKind.proposal => 'proposal',
                        ToolKind.system => 'request',
                      },
                      if (l.bytes > 0) '${(l.bytes / 1024).toStringAsFixed(1)} KB',
                      if (l.message.isNotEmpty) l.message,
                    ].join(' · '),
                    trailing: l.ok ? null : const Tag('error', tone: TagTone.warn),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
