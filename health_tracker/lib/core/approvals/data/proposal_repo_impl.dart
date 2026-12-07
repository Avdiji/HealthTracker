import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/object_ext.dart';
import '../domain/proposal_entity.dart';
import '../domain/proposal_repo.dart';

/// Pending proposals are stored as JSON and survive restarts (F-AP-04).
final class ProposalRepoImpl implements ProposalRepo {
  const ProposalRepoImpl(this._db);
  final AppDatabase _db;

  static Proposal toEntity(ProposalRow r) => Proposal(
    id: r.id,
    kind: ProposalKind.values.byName(r.kind),
    payload: (jsonDecode(r.payloadJson) as Map).cast<String, dynamic>(),
    title: r.title,
    summary: r.summary,
    origin: r.origin,
    handoffId: r.handoffId,
    sourceFile: r.sourceFile,
    createdAt: r.createdAt,
    status: ProposalStatus.values.byName(r.status),
    resolvedAt: r.resolvedAt,
  );

  @override
  Stream<List<Proposal>> watchAll({int limit = 100}) =>
      (_db.select(_db.proposals)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .watch()
          .map((r) => r.map(toEntity).toList());

  SimpleSelectStatement<$ProposalsTable, ProposalRow> get _pending =>
      _db.select(_db.proposals)
        ..where((t) => t.status.equals(ProposalStatus.pending.name))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);

  @override
  Stream<List<Proposal>> watchPending() => _pending.watch().map((r) => r.map(toEntity).toList());

  @override
  Future<List<Proposal>> getPending() async => (await _pending.get()).map(toEntity).toList();

  @override
  Stream<Proposal?> watchById(int id) =>
      (_db.select(_db.proposals)..where((t) => t.id.equals(id))).watchSingleOrNull().map((r) => r?.let(toEntity));

  @override
  Future<Proposal?> byId(int id) async =>
      (await (_db.select(_db.proposals)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(toEntity);

  @override
  Future<int> insert(Proposal p) => _db
      .into(_db.proposals)
      .insert(
        ProposalsCompanion.insert(
          kind: p.kind.name,
          payloadJson: jsonEncode(p.payload),
          title: p.title,
          summary: Value(p.summary),
          origin: p.origin,
          handoffId: Value(p.handoffId),
          sourceFile: Value(p.sourceFile),
          createdAt: Value(p.createdAt),
        ),
      );

  @override
  Future<void> setStatus(int id, ProposalStatus status) => (_db.update(_db.proposals)..where((t) => t.id.equals(id))).write(
    ProposalsCompanion(status: Value(status.name), resolvedAt: Value(DateTime.now())),
  );
}

final proposalRepoProvider = Provider<ProposalRepo>((ref) => ProposalRepoImpl(ref.watch(appDatabaseProvider)));
