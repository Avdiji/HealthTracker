import 'proposal_entity.dart';
import 'proposal_payloads.dart';
import 'proposal_repo.dart';

/// Called by `propose_*` tools. Creates a pending proposal only – never writes user data (F-AP-06).
final class CreateProposalUseCase {
  const CreateProposalUseCase(this._repo);
  final ProposalRepo _repo;

  Future<Proposal> call({
    required ProposalKind kind,
    required Map<String, dynamic> payload,
    required String origin,
    String? handoffId,
    String? sourceFile,
  }) async {
    final normalized = ProposalPayloads.normalize(kind, payload);
    final (title, summary) = ProposalPayloads.describe(kind, normalized);
    final p = Proposal(
      kind: kind,
      payload: normalized,
      title: title,
      summary: summary,
      origin: origin,
      handoffId: handoffId,
      sourceFile: sourceFile,
      createdAt: DateTime.now(),
    );
    final id = await _repo.insert(p);
    return Proposal(
      id: id,
      kind: kind,
      payload: normalized,
      title: title,
      summary: summary,
      origin: origin,
      handoffId: handoffId,
      sourceFile: sourceFile,
      createdAt: p.createdAt,
    );
  }
}

/// The only path that writes AI-generated data: commits the (edited) payload, then marks it approved.
final class ApproveProposalUseCase {
  const ApproveProposalUseCase(this._repo, this._committer);
  final ProposalRepo _repo;
  final ProposalCommitter _committer;

  /// Returns a short confirmation, e.g. "Logged 5 items to lunch".
  Future<String> call(int id, {Map<String, dynamic>? editedPayload}) async {
    final p = await _repo.byId(id);
    if (p == null) throw StateError('Proposal $id not found');
    if (!p.isPending) throw StateError('Proposal $id is already ${p.status.name}');
    final payload = ProposalPayloads.normalize(p.kind, editedPayload ?? p.payload, byUser: editedPayload != null);
    final msg = await _committer.commit(p.kind, payload, sourceFile: p.sourceFile);
    await _repo.setStatus(id, ProposalStatus.approved);
    return msg;
  }
}

final class RejectProposalUseCase {
  const RejectProposalUseCase(this._repo);
  final ProposalRepo _repo;

  Future<void> call(int id) => _repo.setStatus(id, ProposalStatus.rejected);
}
