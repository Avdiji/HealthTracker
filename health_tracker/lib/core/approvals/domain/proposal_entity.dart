enum ProposalKind {
  mealLog('Meal'),
  exercises('Exercises'),
  workout('Workout'),
  sessionLog('Workout log'),
  bodyEntry('Body'),
  intakeTargets('Targets'),
  edit('Change'),
  delete('Delete');

  const ProposalKind(this.label);
  final String label;
}

enum ProposalStatus { pending, approved, rejected }

/// Something the AI proposed through a `propose_*` tool (F-AP-01). Nothing is saved before approval.
final class Proposal {
  const Proposal({
    this.id,
    required this.kind,
    required this.payload,
    required this.title,
    this.summary = '',
    required this.origin,
    this.sourceFile,
    required this.createdAt,
    this.status = ProposalStatus.pending,
    this.resolvedAt,
  });

  final int? id;
  final ProposalKind kind;

  /// Normalised payload, see `ProposalPayloads`.
  final Map<String, dynamic> payload;
  final String title;
  final String summary;

  /// Name of the tool that created it.
  final String origin;
  final String? sourceFile;
  final DateTime createdAt;
  final ProposalStatus status;
  final DateTime? resolvedAt;

  bool get isPending => status == ProposalStatus.pending;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'summary': summary,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
  };
}
