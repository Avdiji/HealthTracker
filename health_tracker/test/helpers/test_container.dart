import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:health_tracker/services/db/app_database.dart';

/// Provider container on a fresh in-memory database.
(ProviderContainer, AppDatabase) testContainer({List<Override> overrides = const []}) {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final c = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db), ...overrides]);
  return (c, db);
}

Future<void> disposeAll(ProviderContainer c, AppDatabase db) async {
  c.dispose();
  await db.close();
}
