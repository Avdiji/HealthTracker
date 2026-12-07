import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import 'proposal_review_screen.dart';

/// Inbox: pending proposals from Claude, plus the recent decisions (F-AP-04).
class ApprovalsInboxScreen extends ConsumerWidget {
  const ApprovalsInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Back')),
      children: [
        const ScreenTitle('From Claude'),
        const SubText('Nothing is saved until you approve it.'),
        AsyncView(
          ref.watch(allProposalsProvider),
          builder: (all) {
            final pending = all.where((p) => p.isPending).toList();
            final done = all.where((p) => !p.isPending).take(20).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pending.isEmpty) const EmptyState('Nothing waiting.'),
                Hairlines(top: 18, children: [for (final p in pending) _row(context, p)]),
                if (done.isNotEmpty) ...[
                  const SectionLabel('Recent', top: 34),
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
    title: p.title,
    subtitle: '${p.summary} · ${DateFmt.relativeDays(p.createdAt)} ${DateFmt.time(p.createdAt)}',
    muted: !p.isPending,
    trailing: switch (p.status) {
      ProposalStatus.pending => const Tag('Review', tone: TagTone.warn),
      ProposalStatus.approved => const Tag('approved'),
      ProposalStatus.rejected => const Tag('rejected', tone: TagTone.amber),
    },
    onTap: () => Routes.push(context, ProposalReviewScreen(id: p.id!)),
  );
}
