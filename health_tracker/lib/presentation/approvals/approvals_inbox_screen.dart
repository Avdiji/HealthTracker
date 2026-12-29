import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../l10n/proposal_text.dart';
import '../common/widgets/widgets.dart';
import 'proposal_review_screen.dart';

/// Inbox: pending proposals from the AI, plus the recent decisions (F-AP-04).
class ApprovalsInboxScreen extends ConsumerWidget {
  const ApprovalsInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmScaffold(
      scroll: true,
      top: TopRow(left: BackLink(l10n.back)),
      children: [
        ScreenTitle(l10n.fromAi),
        SubText(l10n.nothingSavedUntil),
        AsyncView(
          ref.watch(allProposalsProvider),
          builder: (all) {
            final pending = all.where((p) => p.isPending).toList();
            final done = all.where((p) => !p.isPending).take(20).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pending.isEmpty) EmptyState(l10n.nothingWaitingDot),
                Hairlines(top: 18, children: [for (final p in pending) _row(context, p)]),
                if (done.isNotEmpty) ...[
                  SectionLabel(l10n.recent, top: 34),
                  Hairlines(top: 6, children: [for (final p in done) _row(context, p)]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _row(BuildContext context, Proposal p) => ListRow(
    title: p.displayTitle,
    subtitle: '${p.displaySummary} · ${DateFmt.relative(p.createdAt)}',
    muted: !p.isPending,
    trailing: switch (p.status) {
      ProposalStatus.pending => Tag(l10n.review, tone: TagTone.warn),
      ProposalStatus.approved => Tag(l10n.approved),
      ProposalStatus.rejected => Tag(l10n.rejected, tone: TagTone.amber),
    },
    onTap: () => Routes.push(context, ProposalReviewScreen(id: p.id!)),
  );
}
