enum DataCategory {
  profile('Profile & targets'),
  training('Training'),
  nutrition('Nutrition'),
  body('Body & measurements'),
  progress('Progress');

  const DataCategory(this.label);

  /// English, for the AI.
  final String label;
}

/// What the AI may read, and whether it may propose changes (F-AI-09).
final class DataAccessPolicy {
  const DataAccessPolicy({this.shared = const {...DataCategory.values}, this.proposalsEnabled = true});

  final Set<DataCategory> shared;
  final bool proposalsEnabled;

  bool allows(DataCategory c) => shared.contains(c);

  /// A training check reads logged workouts and progress and ends in proposals.
  bool get allowsTrainingCheck => proposalsEnabled && allows(DataCategory.training) && allows(DataCategory.progress);

  DataAccessPolicy toggle(DataCategory c) => DataAccessPolicy(
    shared: allows(c) ? ({...shared}..remove(c)) : {...shared, c},
    proposalsEnabled: proposalsEnabled,
  );

  DataAccessPolicy withProposals(bool v) => DataAccessPolicy(shared: shared, proposalsEnabled: v);

  Map<String, dynamic> toJson() => {'shared': shared.map((c) => c.name).toList(), 'proposals': proposalsEnabled};

  factory DataAccessPolicy.fromJson(Map<String, dynamic> j) => DataAccessPolicy(
    shared: {for (final n in (j['shared'] as List? ?? const [])) ?DataCategory.values.asNameMap()[n]},
    proposalsEnabled: j['proposals'] as bool? ?? true,
  );
}
