import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../body/state/body_provider.dart';
import '../../nutrition/domain/energy_calculator.dart';
import '../data/settings_repo_impl.dart';
import '../domain/settings_usecases.dart';
import '../domain/user_profile_entity.dart';

final profileProvider = StreamProvider<UserProfile?>((ref) => ref.watch(settingsRepoProvider).watchProfile());

/// Latest logged body weight, else the profile weight.
final currentWeightProvider = Provider<double?>((ref) {
  final latest = ref.watch(latestWeightProvider);
  return latest ?? ref.watch(profileProvider).value?.weightKg;
});

/// BMR with the current weight; a neutral default before onboarding.
final currentBmrProvider = Provider<double>((ref) {
  final p = ref.watch(profileProvider).value;
  if (p == null) return 1700;
  return EnergyCalculator.bmrFor(p, weightKg: ref.watch(currentWeightProvider));
});

final saveProfileProvider = Provider((ref) => SaveProfileUseCase(ref.watch(settingsRepoProvider)));
