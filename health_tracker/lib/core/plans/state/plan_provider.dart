import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/plan_repo_impl.dart';
import '../domain/plan_entity.dart';
import '../domain/plan_usecases.dart';

final plansProvider = StreamProvider<List<Plan>>((ref) => ref.watch(planRepoProvider).watchAll());

final savePlanProvider = Provider((ref) => SavePlanUseCase(ref.watch(planRepoProvider)));
final setActivePlanProvider = Provider((ref) => SetActivePlanUseCase(ref.watch(planRepoProvider)));
final deletePlanProvider = Provider((ref) => DeletePlanUseCase(ref.watch(planRepoProvider)));
