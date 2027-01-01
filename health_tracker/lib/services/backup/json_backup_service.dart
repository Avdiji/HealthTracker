import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/constants.dart';
import '../../utils/exceptions/app_exception.dart';
import '../android/app_info.dart';
import '../db/app_database.dart';
import '../db/kv_store.dart';

enum ImportMode { merge, replace }

/// Serialises the whole database to JSON and back (F-DS-02).
/// Excluded: API keys (secure storage, never in the DB), the AI provider settings and the tool log.
final class JsonBackupService {
  const JsonBackupService(this._db);
  final AppDatabase _db;

  static const format = 'healthtracker-backup';
  static const _skipTables = {'tool_calls'};
  static const _skipKeys = {KvKeys.assistantConfig, KvKeys.trainingCheck, KvKeys.backupInfo};

  /// Foreign keys per table: column → referenced table.
  static const _fks = <String, Map<String, String>>{
    'workout_exercises': {'workout_id': 'workouts', 'exercise_id': 'exercises'},
    'sessions': {'workout_id': 'workouts'},
    'set_logs': {'session_id': 'sessions', 'exercise_id': 'exercises'},
    'workout_plans': {'workout_id': 'workouts'},
    'plan_changes': {'workout_id': 'workouts'},
    'order_slots': {'workout_id': 'workouts'},
  };

  /// Natural keys used to find an existing row when merging. Rows of a matched parent keep the existing children.
  static const _match = <String, List<String>>{
    'exercises': ['name'],
    'workouts': ['name'],
    'sessions': ['started_at'],
    'saved_foods': ['name'],
    'food_log': ['logged_at', 'name'],
    'body_entries': ['day'],
    'proposals': ['created_at', 'title'],
  };

  /// Column names per table in the current schema. Columns of older backups that no longer exist are dropped.
  Map<String, Set<String>> get _columns => {
    for (final t in _db.backupTables) t.actualTableName: {for (final c in t.$columns) c.name},
  };

  List<String> get _tables => [
    for (final t in _db.backupTables)
      if (!_skipTables.contains(t.actualTableName)) t.actualTableName,
  ];

  Future<Map<String, dynamic>> export() async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final t in _tables) {
      final rows = await _db.customSelect('SELECT * FROM "$t"').get();
      tables[t] = [
        for (final r in rows)
          if (t != 'key_values' || !_skipKeys.contains(r.data['key'])) r.data,
      ];
    }
    return {
      'format': format,
      'schema_version': AppConstants.backupSchemaVersion,
      'db_schema': _db.schemaVersion,
      'app_version': AppInfo.version,
      'exported_at': DateTime.now().toIso8601String(),
      'tables': tables,
    };
  }

  /// Reads a backup; throws [ImportException] when it isn't one.
  static Map<String, List<Map<String, dynamic>>> parse(String json) {
    final Object? j;
    try {
      j = jsonDecode(json);
    } on FormatException {
      throw const ImportException('This file is not valid JSON.', code: ErrorCode.jsonInvalid);
    }
    if (j is! Map || j['format'] != format || j['tables'] is! Map) {
      throw const ImportException('This is not a FitRep backup.', code: ErrorCode.notABackup);
    }
    if ((j['schema_version'] as num? ?? 0) > AppConstants.backupSchemaVersion) {
      throw const ImportException('This backup was made by a newer version of the app.', code: ErrorCode.backupTooNew);
    }
    return _savedFromFoodsAndDishes({
      for (final e in (j['tables'] as Map).entries)
        e.key as String: [for (final r in e.value as List) (r as Map).cast<String, dynamic>()],
    });
  }

  /// Backups from before schema 3 have foods and dishes instead of saved items. They are converted the same way
  /// as the database migration: a food becomes one portion, a dish one serving with its ingredients as a note.
  static Map<String, List<Map<String, dynamic>>> _savedFromFoodsAndDishes(Map<String, List<Map<String, dynamic>>> t) {
    final foods = t.remove('foods') ?? const [];
    final dishes = t.remove('dishes') ?? const [];
    final ingredients = t.remove('dish_ingredients') ?? const [];
    if (foods.isEmpty && dishes.isEmpty) return t;
    double n(Object? v) => (v as num?)?.toDouble() ?? 0;
    final byId = {for (final f in foods) (f['id'] as num?)?.toInt(): f};
    final saved = <Map<String, dynamic>>[];
    for (final f in foods) {
      double g = 100;
      try {
        final s = jsonDecode(f['servings_json'] as String? ?? '[]') as List;
        if (s.isNotEmpty) g = n((s.first as Map)['grams']);
      } on Object {
        g = 100;
      }
      if (g <= 0) g = 100;
      final brand = f['brand'] as String? ?? '';
      saved.add({
        'name': brand.isEmpty ? f['name'] : '${f['name']} · $brand',
        'grams': g,
        'kcal': n(f['kcal100']) * g / 100,
        'protein': n(f['protein100']) * g / 100,
        'carbs': n(f['carbs100']) * g / 100,
        'fat': n(f['fat100']) * g / 100,
        'barcode': f['barcode'],
        'source': f['source'] == 'seed' ? 'manual' : f['source'] ?? 'manual',
        'favorite': f['favorite'] ?? 0,
        'created_at': ?f['created_at'],
        'last_used_at': f['last_used_at'],
      });
    }
    for (final d in dishes) {
      final servings = n(d['servings']) <= 0 ? 1.0 : n(d['servings']);
      final ings = ingredients.where((i) => i['dish_id'] == d['id']).toList()
        ..sort((a, b) => n(a['position']).compareTo(n(b['position'])));
      var grams = 0.0, kcal = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0;
      final labels = <String>[];
      for (final i in ings) {
        final f = byId[(i['food_id'] as num?)?.toInt()];
        if (f == null) continue;
        final g = n(i['grams']);
        grams += g;
        kcal += n(f['kcal100']) * g / 100;
        protein += n(f['protein100']) * g / 100;
        carbs += n(f['carbs100']) * g / 100;
        fat += n(f['fat100']) * g / 100;
        labels.add('${f['name']} ${g.round()} g');
      }
      saved.add({
        'name': d['name'],
        'grams': grams <= 0 ? null : grams / servings,
        'kcal': kcal / servings,
        'protein': protein / servings,
        'carbs': carbs / servings,
        'fat': fat / servings,
        'note': [d['notes'] as String? ?? '', labels.join(', ')].where((x) => x.trim().isNotEmpty).join('\n'),
        'source': d['source'] ?? 'manual',
        'favorite': d['favorite'] ?? 0,
        'created_at': ?d['created_at'],
        'last_used_at': d['last_used_at'],
      });
    }
    return {
      ...t,
      'saved_foods': [...?t['saved_foods'], ...saved],
    };
  }

  /// Imports [tables]. Returns the number of inserted rows per table.
  Future<Map<String, int>> import(Map<String, List<Map<String, dynamic>>> tables, ImportMode mode) async {
    final counts = <String, int>{};
    await _db.transaction(() async {
      if (mode == ImportMode.replace) {
        for (final t in _tables.reversed) {
          if (t == 'key_values') {
            await _db.customStatement(
              'DELETE FROM key_values WHERE key NOT IN (${_skipKeys.map((_) => '?').join(',')})',
              _skipKeys.toList(),
            );
          } else {
            await _db.customStatement('DELETE FROM "$t"');
          }
        }
      }
      final columns = _columns;
      final idMap = <String, Map<int, int>>{};
      final skippedParents = <String, Set<int>>{};
      for (final t in _tables) {
        final rows = tables[t] ?? const [];
        // There is only one order: merging keeps the one on the phone.
        if (t == 'order_slots' && mode == ImportMode.merge && await _hasOrder()) continue;
        var n = 0;
        for (final raw in rows) {
          final row = Map<String, dynamic>.of(raw)..removeWhere((k, _) => !columns[t]!.contains(k));
          // Plans (v2), foods and dishes (v3) were removed; their proposals can't be approved any more.
          if (t == 'proposals' && const {'plan', 'food', 'dish'}.contains(row['kind'])) continue;
          // The same goes for changes to activities, which were removed in v7.
          if (t == 'proposals' && '${row['payload_json']}'.contains('"type":"activity"')) continue;
          if (t == 'key_values') {
            if (_skipKeys.contains(row['key'])) continue;
            await _insert(t, row, orIgnore: mode == ImportMode.merge);
            n++;
            continue;
          }
          final oldId = (row['id'] as num?)?.toInt();
          // Re-point foreign keys; drop children of parents that were matched instead of inserted.
          var orphan = false;
          for (final fk in (_fks[t] ?? const <String, String>{}).entries) {
            final v = (row[fk.key] as num?)?.toInt();
            if (v == null) continue;
            final mapped = idMap[fk.value]?[v];
            if (mode == ImportMode.merge && (skippedParents[fk.value]?.contains(v) ?? false) && _isOwner(t, fk.key)) {
              orphan = true;
              break;
            }
            row[fk.key] = mapped ?? (mode == ImportMode.replace ? v : null);
            // A required link that can't be resolved: skip the row rather than break a foreign key.
            if (row[fk.key] == null && !_nullable(t, fk.key)) orphan = true;
          }
          if (orphan) continue;
          if (mode == ImportMode.merge) {
            final existing = await _findExisting(t, row);
            if (existing != null) {
              if (oldId != null) {
                (idMap[t] ??= {})[oldId] = existing;
                (skippedParents[t] ??= {}).add(oldId);
              }
              continue;
            }
            row.remove('id');
          }
          final newId = await _insert(t, row);
          if (oldId != null) (idMap[t] ??= {})[oldId] = mode == ImportMode.replace ? oldId : newId;
          n++;
        }
        counts[t] = n;
      }
      // A workout has one plan: being in the order wins.
      await _db.customStatement(
        'DELETE FROM workout_plans WHERE workout_id IN (SELECT workout_id FROM order_slots WHERE workout_id IS NOT NULL)',
      );
    });
    // The raw statements above don't tell open screens that anything changed.
    _db.markTablesUpdated(_db.backupTables);
    return counts;
  }

  /// The parent a child row belongs to. Children of a parent that was matched (not inserted) are skipped on merge.
  static bool _isOwner(String table, String column) => switch ((table, column)) {
    ('workout_exercises', 'workout_id') || ('set_logs', 'session_id') => true,
    ('workout_plans', _) || ('plan_changes', _) => true,
    _ => false,
  };

  static bool _nullable(String table, String column) => switch ((table, column)) {
    ('sessions', _) || ('food_log', _) => true,
    _ => false,
  };

  Future<bool> _hasOrder() async => (await _db.customSelect('SELECT 1 FROM order_slots LIMIT 1').get()).isNotEmpty;

  Future<int?> _findExisting(String t, Map<String, dynamic> row) async {
    final keys = _match[t];
    if (keys == null) return null;
    final where = keys.map((k) => row[k] == null ? '"$k" IS NULL' : 'lower("$k") = lower(?)').join(' AND ');
    final args = [for (final k in keys) ?row[k]];
    final r = await _db
        .customSelect(
          'SELECT id FROM "$t" WHERE $where LIMIT 1',
          variables: [for (final a in args) Variable<Object>(a)],
        )
        .getSingleOrNull();
    return r?.read<int>('id');
  }

  Future<int> _insert(String t, Map<String, dynamic> row, {bool orIgnore = false}) {
    final cols = row.keys.toList();
    return _db.customInsert(
      'INSERT ${orIgnore ? 'OR IGNORE ' : ''}INTO "$t" (${cols.map((c) => '"$c"').join(',')}) VALUES (${cols.map((_) => '?').join(',')})',
      variables: [
        for (final c in cols) row[c] == null ? const Variable<Object>(null) : Variable<Object>(row[c] as Object),
      ],
    );
  }
}

final jsonBackupServiceProvider = Provider<JsonBackupService>(
  (ref) => JsonBackupService(ref.watch(appDatabaseProvider)),
);
