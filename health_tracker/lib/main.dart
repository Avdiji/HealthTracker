import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'services/android/app_info.dart';
import 'services/db/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(); // all languages
  await AppInfo.load();
  final db = AppDatabase();
  final container = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);
  runApp(UncontrolledProviderScope(container: container, child: const HealthTrackerApp()));
}
