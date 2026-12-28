import 'body_entry_entity.dart';

abstract interface class BodyRepo {
  /// All entries, oldest first.
  Stream<List<BodyEntry>> watchAll();
  Future<List<BodyEntry>> getRange(DateTime from, DateTime to);
  Future<BodyEntry?> byId(int id);
  Future<BodyEntry?> latestWeight();

  /// Merges into the entry of the same day if there is one.
  Future<void> upsert(BodyEntry entry);

  /// Overwrites the entry as it is; missing values are cleared.
  Future<void> update(BodyEntry entry);
  Future<void> delete(int id);
}
