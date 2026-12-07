import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/workout_repo_impl.dart';
import '../domain/workout_entity.dart';
import '../domain/workout_usecases.dart';

final workoutsProvider = StreamProvider<List<Workout>>((ref) => ref.watch(workoutRepoProvider).watchAll());

final saveWorkoutProvider = Provider((ref) => SaveWorkoutUseCase(ref.watch(workoutRepoProvider)));
final duplicateWorkoutProvider = Provider((ref) => DuplicateWorkoutUseCase(ref.watch(workoutRepoProvider)));
final deleteWorkoutProvider = Provider((ref) => DeleteWorkoutUseCase(ref.watch(workoutRepoProvider)));
