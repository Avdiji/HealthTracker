import '../../../utils/exceptions/app_exception.dart';
import 'body_entry_entity.dart';
import 'body_repo.dart';

final class LogBodyEntryUseCase {
  const LogBodyEntryUseCase(this._repo);
  final BodyRepo _repo;

  Future<void> call(BodyEntry e) {
    for (final v in [e.weight, e.waist, e.chest, e.arm, e.hips]) {
      if (v != null && (v <= 0 || v > 500)) {
        throw const ValidationException('Please enter a realistic value.', code: ErrorCode.unrealisticValue);
      }
    }
    if (e.weight == null && !e.hasMeasurements) {
      throw const ValidationException('Enter at least one value.', code: ErrorCode.valueMissing);
    }
    return _repo.upsert(e);
  }
}

final class DeleteBodyEntryUseCase {
  const DeleteBodyEntryUseCase(this._repo);
  final BodyRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}

/// Trailing moving average over [days] calendar days (F-PR-03).
List<double?> movingAverage(List<BodyEntry> entries, {int days = 7}) {
  final out = <double?>[];
  for (final e in entries) {
    final from = e.day.subtract(Duration(days: days - 1));
    final window = entries.where((x) => x.weight != null && !x.day.isBefore(from) && !x.day.isAfter(e.day)).toList();
    out.add(window.isEmpty ? null : window.map((x) => x.weight!).reduce((a, b) => a + b) / window.length);
  }
  return out;
}
