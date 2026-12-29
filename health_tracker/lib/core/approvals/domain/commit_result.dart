import '../../nutrition/domain/food_log_entry_entity.dart';
import 'proposal_entity.dart';

/// What was written by an approved proposal or a file import, for the confirmation shown to the user.
final class CommitResult {
  const CommitResult(this.kind, {this.count = 1, this.name, this.record, this.meal, this.savedForLater = 0});

  final ProposalKind kind;

  /// Records written: dishes, exercises, workouts, …
  final int count;

  /// The saved workout.
  final String? name;

  /// The item of a change or deletion, when it was only one.
  final Map<String, dynamic>? record;
  final Meal? meal;

  /// Dishes that also went to the Saved list.
  final int savedForLater;
}
