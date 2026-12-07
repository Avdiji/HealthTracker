import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/exercises/data/exercise_repo_impl.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/foods/data/food_repo_impl.dart';
import '../../core/foods/domain/food_entity.dart';
import 'kv_store.dart';

/// Fills an empty database with the editable default exercise library and a few common foods (F-WO-01).
final class SeedService {
  const SeedService(this._ref);
  final Ref _ref;

  Future<void> seedIfNeeded() async {
    final kv = _ref.read(kvStoreProvider);
    if (await kv.read(KvKeys.seeded) != null) return;

    final exercises = _ref.read(exerciseRepoProvider);
    if (await exercises.count() == 0) {
      final list = jsonDecode(await rootBundle.loadString('assets/seed/exercises.json')) as List;
      for (final e in list) {
        await exercises.save(Exercise.fromJson((e as Map).cast<String, dynamic>(), source: 'seed'));
      }
    }

    final foods = _ref.read(foodRepoProvider);
    if ((await foods.recent(limit: 1)).isEmpty) {
      final list = jsonDecode(await rootBundle.loadString('assets/seed/foods.json')) as List;
      for (final raw in list) {
        final f = (raw as Map).cast<String, dynamic>();
        await foods.save(
          Food(
            name: f['name'] as String,
            kcal100: (f['kcal'] as num).toDouble(),
            protein100: (f['p'] as num).toDouble(),
            carbs100: (f['c'] as num).toDouble(),
            fat100: (f['f'] as num).toDouble(),
            servings: [
              for (final s in (f['servings'] as List? ?? const []))
                Serving((s as List)[0] as String, (s[1] as num).toDouble()),
            ],
            source: FoodSource.seed,
          ),
        );
      }
    }
    await kv.write(KvKeys.seeded, {'at': DateTime.now().toIso8601String()});
  }
}

final seedServiceProvider = Provider<SeedService>((ref) => SeedService(ref));
