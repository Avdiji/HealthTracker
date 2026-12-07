import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../approvals/data/proposal_committer.dart';
import '../data/parsers/body_csv_parser.dart';
import '../data/parsers/json_payload_parser.dart';
import '../data/parsers/workout_log_csv_parser.dart';
import '../domain/import_parser.dart';
import '../domain/import_usecases.dart';

final importParsersProvider = Provider<List<ImportParser>>(
  (ref) => const [JsonPayloadParser(), WorkoutLogCsvParser(), BodyCsvParser()],
);
final routeImportProvider = Provider((ref) => RouteImportUseCase(ref.watch(importParsersProvider)));
final parseImportProvider = Provider((ref) => ParseImportUseCase(ref.watch(importParsersProvider)));
final commitImportProvider = Provider((ref) => CommitImportUseCase(ref.watch(proposalCommitterProvider)));
