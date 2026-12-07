import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/imports/data/parsers/body_csv_parser.dart';
import 'package:health_tracker/core/imports/data/parsers/json_payload_parser.dart';
import 'package:health_tracker/core/imports/data/parsers/workout_log_csv_parser.dart';
import 'package:health_tracker/core/imports/domain/import_kind.dart';
import 'package:health_tracker/core/imports/domain/import_usecases.dart';

ImportSource _src(String name, String text) => ImportSource(name: name, path: null, text: text, mimeType: 'text/csv');

void main() {
  const parsers = [JsonPayloadParser(), WorkoutLogCsvParser(), BodyCsvParser()];

  test('Strong-style workout CSV becomes a session log', () {
    const csv =
        'Date,Workout Name,Duration,Exercise Name,Set Order,Weight,Reps,Distance,Seconds\n'
        '2026-11-02 18:00:00,Lower A,1h 5m,Back Squat,1,100,5,0,0\n'
        '2026-11-02 18:00:00,Lower A,1h 5m,Back Squat,2,105,5,0,0\n'
        '2026-11-02 18:00:00,Lower A,1h 5m,Plank,1,0,0,0,60\n'
        '2026-11-04 18:00:00,Upper A,50m,Bench Press,1,80,8,0,0\n';
    final s = _src('strong.csv', csv);
    expect(const RouteImportUseCase(parsers)(s), ImportRoute.parsed);
    final r = const ParseImportUseCase(parsers)(s);
    expect(r.kind, ProposalKind.sessionLog);
    final sessions = r.payload['sessions'] as List;
    expect(sessions, hasLength(2));
    final first = sessions.first as Map;
    expect(first.containsKey('duration_min'), isFalse);
    final ex = first['exercises'] as List;
    expect(ex, hasLength(2));
    expect(((ex.first as Map)['sets'] as List), hasLength(2));
    expect((ex.last as Map)['tracking_type'], 'time');
  });

  test('body CSV with semicolons and decimal commas', () {
    const csv = 'Datum;Gewicht;Taille\n01.11.2026;82,4;90\n02.11.2026;82,1;\n';
    final r = const ParseImportUseCase(parsers)(_src('scale.csv', csv));
    expect(r.kind, ProposalKind.bodyEntry);
    final e = r.payload['entries'] as List;
    expect((e.first as Map)['weight_kg'], 82.4);
    expect((e.first as Map)['waist_cm'], 90);
  });

  test('backups and unknown files are routed elsewhere', () {
    expect(
      const RouteImportUseCase(parsers)(_src('b.json', '{"format":"healthtracker-backup","tables":{}}')),
      ImportRoute.backup,
    );
    expect(
      const RouteImportUseCase(parsers)(
        const ImportSource(name: 'plan.pdf', path: '/x/plan.pdf', mimeType: 'application/pdf'),
      ),
      ImportRoute.handoff,
    );
  });
}
