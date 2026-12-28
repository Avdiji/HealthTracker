import 'record_type.dart';

/// Reads and changes existing records for edit and delete proposals. Implemented in data/.
abstract interface class RecordStore {
  /// The record as the read tools show it, or null when it doesn't exist. Also used to notice that a record changed
  /// between proposal and approval. For deletions it includes what would be deleted along with it.
  Future<Map<String, dynamic>?> snapshot(RecordType type, int id, {bool forDelete = false});

  /// Throws a `ValidationException` when [set] can't be applied to the record.
  Future<void> check(RecordType type, int id, Map<String, dynamic> set);

  /// Applies normalised fields. Only called while committing an approved proposal.
  Future<void> apply(RecordType type, int id, Map<String, dynamic> set);

  /// Only called while committing an approved proposal.
  Future<void> delete(RecordType type, int id);
}
