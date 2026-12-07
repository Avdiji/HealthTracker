import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/proposal_committer.dart';
import '../data/proposal_repo_impl.dart';
import '../domain/proposal_entity.dart';
import '../domain/proposal_usecases.dart';

final pendingProposalsProvider = StreamProvider<List<Proposal>>(
  (ref) => ref.watch(proposalRepoProvider).watchPending(),
);

/// Inbox badge count.
final pendingCountProvider = Provider<int>((ref) => ref.watch(pendingProposalsProvider).value?.length ?? 0);

final allProposalsProvider = StreamProvider<List<Proposal>>((ref) => ref.watch(proposalRepoProvider).watchAll());
final proposalByIdProvider = StreamProvider.family<Proposal?, int>(
  (ref, id) => ref.watch(proposalRepoProvider).watchById(id),
);

final createProposalProvider = Provider((ref) => CreateProposalUseCase(ref.watch(proposalRepoProvider)));
final approveProposalProvider = Provider(
  (ref) => ApproveProposalUseCase(ref.watch(proposalRepoProvider), ref.watch(proposalCommitterProvider)),
);
final rejectProposalProvider = Provider((ref) => RejectProposalUseCase(ref.watch(proposalRepoProvider)));
