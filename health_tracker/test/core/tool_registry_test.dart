import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/services/mcp/mcp_server.dart';

import '../helpers/test_container.dart';

final _registry = Provider((ref) => ToolRegistry(ref, ref.watch(assistantRepoProvider)));

void main() {
  test('MCP dispatch: initialize, tools/list, unknown method, notifications', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final server = McpServer(c.read(_registry));

    final init = await server.handle({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'initialize',
      'params': {'protocolVersion': '2025-06-18'},
    });
    expect(init!['result']['protocolVersion'], '2025-06-18');

    final list = await server.handle({'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'});
    final names = [for (final t in list!['result']['tools'] as List) (t as Map)['name']];
    expect(names, containsAll(['get_profile', 'get_nutrition_log', 'propose_meal_log']));
    expect(
      names,
      isNot(
        anyOf(contains('propose_food'), contains('propose_dish'), contains('search_foods'), contains('list_dishes')),
      ),
      reason: 'Claude can only log dishes; it has no food or dish library',
    );
    expect(
      names.where((n) => (n as String).startsWith('set_') || n.startsWith('delete_')),
      isEmpty,
      reason: 'tools only read or propose',
    );

    final unknown = await server.handle({'jsonrpc': '2.0', 'id': 3, 'method': 'resources/list'});
    expect(unknown!['error']['code'], -32601);

    expect(await server.handle({'jsonrpc': '2.0', 'method': 'notifications/initialized'}), isNull);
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
    expect(tools.where((t) => (t['name'] as String).startsWith('propose_')), isEmpty);

    final ok = await reg.callTool('list_exercises', {});
    expect(ok.isError, isFalse);
    expect(await db.select(db.toolCalls).get(), hasLength(3), reason: 'every call is logged');
  });
}
