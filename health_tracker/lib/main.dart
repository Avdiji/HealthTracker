import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'services/db/app_database.dart';
import 'services/db/seed_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en');
  final db = AppDatabase();
  final container = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);
  await container.read(seedServiceProvider).seedIfNeeded();
  runApp(UncontrolledProviderScope(container: container, child: const HealthTrackerApp()));
}
