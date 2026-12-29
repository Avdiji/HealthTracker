import 'commit_result.dart';
import 'proposal_entity.dart';

abstract interface class ProposalRepo {
  Stream<List<Proposal>> watchAll({int limit = 100});
  Stream<List<Proposal>> watchPending();
  Future<List<Proposal>> getPending();
  Stream<Proposal?> watchById(int id);
  Future<Proposal?> byId(int id);
  Future<int> insert(Proposal p);
  Future<void> setStatus(int id, ProposalStatus status);
}

/// Writes an approved payload into the user's data. Implemented in data/ (routes to the feature repos).
abstract interface class ProposalCommitter {
  /// Commits in one transaction. [source] tags created records: "ai" or "import".
  Future<CommitResult> commit(
    ProposalKind kind,
    Map<String, dynamic> payload, {
    String source = 'ai',
    String? sourceFile,
  });
}
