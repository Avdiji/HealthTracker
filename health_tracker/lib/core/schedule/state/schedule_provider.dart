import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/schedule_repo_impl.dart';
import '../domain/schedule_entity.dart';
import '../domain/schedule_usecases.dart';

/// All plans and what was done for them. What is due depends on the day: `schedule.open(Days.today)`.
final scheduleProvider = StreamProvider<Schedule>((ref) => ref.watch(scheduleRepoProvider).watch());

final savePlanProvider = Provider((ref) => SavePlanUseCase(ref.watch(scheduleRepoProvider)));
final skipPlannedProvider = Provider((ref) => SkipPlannedUseCase(ref.watch(scheduleRepoProvider)));
final movePlannedProvider = Provider((ref) => MovePlannedUseCase(ref.watch(scheduleRepoProvider)));
final missedRemindersProvider = Provider((ref) => const MissedRemindersUseCase());
