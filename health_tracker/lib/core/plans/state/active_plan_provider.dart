import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/plan_repo_impl.dart';
import '../domain/plan_entity.dart';

final activePlanProvider = StreamProvider<Plan?>((ref) => ref.watch(planRepoProvider).watchActive());
