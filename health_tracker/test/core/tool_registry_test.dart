import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';

import '../helpers/test_container.dart';

final _registry = Provider((ref) => ToolRegistry(ref, ref.watch(assistantRepoProvider)));

void main() {
  test('tools only read or propose, and there is no food library', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final names = [for (final t in await c.read(_registry).listTools()) t.name];
    expect(
      names,
      containsAll(['get_profile', 'get_nutrition_log', 'propose_meal_log', 'propose_edit', 'propose_delete']),
    );
    expect(names.where((n) => !RegExp('^(get|list|propose)_').hasMatch(n)), isEmpty);
    expect(names.where((n) => n.contains('saved') || n.contains('dish')), isEmpty);
  });

  test('data access policy blocks categories and proposals', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final repo = c.read(assistantRepoProvider);
    final reg = c.read(_registry);

    await repo.savePolicy(const DataAccessPolicy(shared: {DataCategory.training}, proposalsEnabled: false));

    final blocked = await reg.callTool('get_nutrition_log', {});
    expect(blocked.isError, isTrue);
    expect(blocked.text, contains('Not shared'));

    final proposal = await reg.callTool('propose_meal_log', {
      'meal': 'lunch',
      'dishes': [
        {'name': 'X', 'kcal': 100},
      ],
    });
    expect(proposal.isError, isTrue);
    final tools = await reg.listTools();
    expect(tools.where((t) => t.name.startsWith('propose_')), isEmpty);

    final ok = await reg.callTool('list_exercises', {});
    expect(ok.isError, isFalse);
    expect(await db.select(db.toolCalls).get(), hasLength(3), reason: 'every call is logged');
  });

  test('the attached file comes from the app, never from the model', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final reg = c.read(_registry);
    const meal = {
      'meal': 'lunch',
      '_source_file': '/evil',
      'dishes': [
        {'name': 'X', 'kcal': 100},
      ],
    };
    final r = await reg.callTool('propose_meal_log', meal, sourceFile: '/photo.jpg');
    expect(r.proposalId, isNotNull);
    await reg.callTool('propose_meal_log', meal);
    final rows = await db.select(db.proposals).get();
    expect(rows.map((p) => p.sourceFile), ['/photo.jpg', null]);
  });
}
