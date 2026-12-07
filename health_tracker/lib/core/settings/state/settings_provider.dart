import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/formatters/units.dart';
import '../data/settings_repo_impl.dart';
import '../domain/app_settings_entity.dart';
import '../domain/settings_usecases.dart';

final settingsProvider = StreamProvider<AppSettings>((ref) => ref.watch(settingsRepoProvider).watchSettings());

/// Current unit preferences; metric until settings are loaded.
final unitsProvider = Provider<Units>((ref) => ref.watch(settingsProvider).value?.units ?? const Units());

final updateSettingsProvider = Provider((ref) => UpdateSettingsUseCase(ref.watch(settingsRepoProvider)));
